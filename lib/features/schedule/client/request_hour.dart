import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/auth_api.dart';
import '../booking_row.dart';
import '../domain/booking.dart';
import '../domain/hours.dart';
import 'fixed_week.dart';

/// Asks for one open hour, or starts a fixed week from it.
class RequestHourPage extends StatefulWidget {
  const RequestHourPage({
    required this.desk,
    required this.hour,
    this.hours = const [],
    super.key,
  });

  final Desk desk;
  final OpenHour hour;

  /// The other open hours, for a fixed week.
  final List<OpenHour> hours;

  @override
  State<RequestHourPage> createState() => _RequestHourPageState();
}

class _RequestHourPageState extends State<RequestHourPage> with Acting {
  Booking? _sent;

  Future<void> _send() async {
    Booking? sent;
    final done = await act(() async {
      sent = Booking.fromJson(
        await widget.desk.api.post('/v1/bookings', widget.hour.body),
      );
    });
    // Also after a refusal: the hour may be gone.
    widget.desk.changes.ring();
    if (done && mounted) setState(() => _sent = sent);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final hour = widget.hour;
    final sent = _sent;
    final day = dates.day(hour.startsAt);
    if (sent != null) {
      return PageFrame(
        eyebrow: day,
        title: hour.time,
        lead: l10n.requestSentLead,
        actions: [
          PrimaryButton(
            label: l10n.backToWeek,
            onPressed: () => Navigator.pop(context),
          ),
        ],
        children: [BookingRow(booking: sent, title: day, sub: '')],
      );
    }
    return PageFrame(
      eyebrow: day,
      title: hour.time,
      lead: l10n.hourIsOpen,
      error: error,
      actions: [
        PrimaryButton(label: l10n.requestHour, onPressed: busy ? null : _send),
        if (widget.hours.isNotEmpty)
          CardButton(
            label: l10n.requestEveryWeek,
            onPressed: busy
                ? null
                : () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => FixedWeekPage(
                        desk: widget.desk,
                        hours: widget.hours,
                        start: hour,
                      ),
                    ),
                  ),
          ),
        TextLink(
          label: l10n.backToHours,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// The open hours of one day, to replace a date a fixed week could not take.
class PickHourPage extends StatelessWidget {
  const PickHourPage({required this.desk, required this.day, super.key});

  final Desk desk;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final from = DateTime(day.year, day.month, day.day);
    return Loader(
      load: () =>
          loadHours(desk.api, from, DateTime(day.year, day.month, day.day + 1)),
      builder: (context, page, reload) => PageFrame(
        eyebrow: context.dates.day(day),
        title: context.l10n.pickAnotherHour,
        lead: page.open.isEmpty
            ? context.l10n.noHoursOn(context.dates.weekday(day))
            : '',
        children: [
          for (final hour in page.open)
            RecordRow(
              lead: hour.time,
              title: context.dates.weekday(hour.startsAt),
              sub: context.l10n.tapToRequest,
              onTap: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => RequestHourPage(desk: desk, hour: hour),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// True when the API said there is no free date at all.
bool isNoFreeDates(Object error) =>
    error is AuthException && error.code == 'no_free_dates';
