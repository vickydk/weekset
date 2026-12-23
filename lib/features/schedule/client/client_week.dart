import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/status_chip.dart';
import '../booking_row.dart';
import '../domain/booking.dart';
import '../domain/hours.dart';
import 'request_hour.dart';
import 'session_page.dart';

const daysAhead = 14;

/// The client's Schedule tab: open hours to ask for, and their own sessions.
class ClientWeekPage extends StatelessWidget {
  const ClientWeekPage({required this.desk, super.key});

  final Desk desk;

  Future<(HoursPage, List<Booking>)> _load() async {
    final now = desk.now();
    final until = now.add(const Duration(days: daysAhead));
    final hours = loadHours(desk.api, now, until);
    // A session that runs now is still the client's.
    final from = now.subtract(const Duration(hours: 2));
    final mine = loadBookings(
      desk.api,
      from,
      from.add(const Duration(days: daysAhead)),
    );
    return (await hours, await mine);
  }

  @override
  Widget build(BuildContext context) {
    return Loader(
      tab: true,
      load: _load,
      listen: desk.changes,
      builder: (context, data, reload) => ClientWeekView(
        now: desk.now(),
        hours: data.$1.open,
        bookings: data.$2,
        onRefresh: reload,
        onHour: (hour) => open<void>(
          context,
          RequestHourPage(desk: desk, hour: hour, hours: data.$1.open),
        ),
        onBooking: (booking) =>
            open<void>(context, SessionPage(desk: desk, booking: booking)),
      ),
    );
  }
}

class ClientWeekView extends StatefulWidget {
  const ClientWeekView({
    required this.now,
    required this.hours,
    required this.bookings,
    required this.onHour,
    required this.onBooking,
    this.onRefresh,
    super.key,
  });

  final DateTime now;
  final List<OpenHour> hours;
  final List<Booking> bookings;
  final ValueChanged<OpenHour> onHour;
  final ValueChanged<Booking> onBooking;
  final Future<void> Function()? onRefresh;

  @override
  State<ClientWeekView> createState() => _ClientWeekViewState();
}

class _ClientWeekViewState extends State<ClientWeekView> {
  int? _day;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final days = daysFrom(widget.now, daysAhead);
    bool empty(DateTime day) =>
        !widget.hours.any((hour) => sameDay(hour.startsAt, day));
    final first = days.indexWhere((day) => !empty(day));
    final selected = _day ?? (first < 0 ? 0 : first);
    final day = days[selected];
    final open = [
      for (final hour in widget.hours)
        if (sameDay(hour.startsAt, day)) hour,
    ];
    final mine = [
      for (final booking in widget.bookings)
        if (booking.isOpen) booking,
    ];
    final over = [
      for (final booking in widget.bookings)
        // A session the client cancelled needs nothing more. One the trainer
        // cancelled is news.
        if (!booking.isOpen &&
            (booking.status != SessionStatus.cancelled || booking.byTrainer) &&
            sameDay(booking.startsAt, day))
          booking,
    ];
    return PageFrame(
      tab: true,
      title: selected < 7 ? l10n.thisWeek : l10n.nextWeek,
      onRefresh: widget.onRefresh,
      children: [
        if (widget.hours.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(l10n.noHoursPublished, style: rowQuiet),
          )
        else ...[
          DayStrip(
            days: days,
            selected: selected,
            isEmpty: empty,
            onSelected: (next) => setState(() => _day = next),
          ),
          SectionLabel(l10n.open),
          if (open.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l10n.noHoursOn(dates.weekday(day)), style: rowQuiet),
            ),
          for (final hour in open)
            RecordRow(
              lead: hour.time,
              title: dates.weekday(hour.startsAt),
              sub: l10n.tapToRequest,
              trailing: RowNote(l10n.open, color: AppColors.lime),
              onTap: () => widget.onHour(hour),
            ),
        ],
        if (mine.isNotEmpty) SectionLabel(l10n.yours),
        for (final booking in mine)
          BookingRow(
            booking: booking,
            title: dates.day(booking.startsAt),
            sub: booking.move != null
                ? l10n.asksFor(hourOf(booking.move!.startsAt))
                : booking.status == SessionStatus.requested
                ? l10n.waitingFor(firstName(booking.trainerName))
                : booking.trainerName,
            onTap: () => widget.onBooking(booking),
          ),
        for (final booking in over)
          BookingRow(
            booking: booking,
            title: dates.day(booking.startsAt),
            sub: booking.byTrainer
                ? l10n.trainerCancelled(firstName(booking.trainerName))
                : booking.trainerName,
          ),
      ],
    );
  }
}
