import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_chip.dart';
import '../balance/balance.dart';
import '../exercise/movement.dart';
import '../balance/client_balance.dart';
import '../inbox/inbox.dart';
import '../schedule/booking_row.dart';
import '../schedule/client/client_week.dart';
import '../schedule/client/session_page.dart';
import '../schedule/domain/booking.dart';
import '../schedule/domain/hours.dart';
import '../solo/solo_day.dart';
import 'home.dart';

/// What the client's Home shows.
class ClientDay {
  const ClientDay({
    required this.home,
    required this.bookings,
    required this.balance,
    required this.hours,
    this.trainerName = '',
    this.lowClosed = false,
    this.unread = 0,
  });

  final Home home;

  /// The next fourteen days, first to last.
  final List<Booking> bookings;
  final Balance balance;
  final List<OpenHour> hours;
  final String trainerName;

  /// The client closed the notice about few sessions for this balance.
  final bool lowClosed;
  final int unread;
}

String _closedKey(Desk desk) =>
    'seen.low.${desk.person.id}.${desk.membership.fitnessCenterId}';

class ClientHome extends StatelessWidget {
  const ClientHome({required this.desk, required this.onSchedule, super.key});

  final Desk desk;
  final VoidCallback onSchedule;

  Future<ClientDay> _load() async {
    final now = desk.now();
    final until = now.add(const Duration(days: daysAhead));
    final from = now.subtract(const Duration(hours: 2));
    final (home, bookings, balance, hours, notices) = await (
      loadHome(desk.api),
      loadBookings(desk.api, from, from.add(const Duration(days: daysAhead))),
      desk.api.get('/v1/balance'),
      loadHours(desk.api, now, until),
      loadNotices(desk.api),
    ).wait;
    final key = trainerKey(desk.membership.fitnessCenterId);
    var trainer = '';
    for (final booking in bookings) {
      if (!booking.cover) trainer = booking.trainerName;
    }
    if (trainer.isEmpty) {
      trainer = await desk.store.read(key) ?? '';
    } else {
      await desk.store.write(key, trainer);
    }
    final money = Balance.fromJson(balance);
    return ClientDay(
      home: home,
      bookings: bookings,
      balance: money,
      hours: hours.open,
      trainerName: trainer,
      lowClosed: await desk.store.read(_closedKey(desk)) == money.version,
      unread: notices.where((row) => !row.read).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Loader(
      tab: true,
      load: _load,
      listen: desk.changes,
      builder: (context, day, reload) => ClientHomeView(
        desk: desk,
        day: day,
        onRefresh: reload,
        onSchedule: onSchedule,
        onBooking: (booking) =>
            open<void>(context, SessionPage(desk: desk, booking: booking)),
        onSolo: () => open<void>(
          context,
          SoloDayPage(
            desk: desk,
            trainerName: _trainer(context.l10n, day.trainerName),
          ),
        ),
        onBalance: () => open<void>(
          context,
          ClientBalancePage(
            desk: desk,
            trainerName: _trainer(context.l10n, day.trainerName),
          ),
        ),
        onUpdates: () => open<void>(context, InboxPage(desk: desk)),
        onCloseLow: () async {
          await desk.store.write(_closedKey(desk), day.balance.version);
          await reload();
        },
      ),
    );
  }
}

String _trainer(AppLocalizations l10n, String name) =>
    name.isEmpty ? l10n.yourTrainer : firstName(name);

class ClientHomeView extends StatelessWidget {
  const ClientHomeView({
    required this.desk,
    required this.day,
    required this.onSchedule,
    required this.onBooking,
    required this.onSolo,
    required this.onBalance,
    required this.onUpdates,
    required this.onCloseLow,
    this.onRefresh,
    super.key,
  });

  final Desk desk;
  final ClientDay day;
  final VoidCallback onSchedule;
  final ValueChanged<Booking> onBooking;
  final VoidCallback onSolo;
  final VoidCallback onBalance;
  final VoidCallback onUpdates;
  final VoidCallback onCloseLow;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final now = desk.now();
    final ahead = [
      for (final booking in day.bookings)
        if (booking.isOpen) booking,
    ];
    final today = [
      for (final booking in ahead)
        if (sameDay(booking.startsAt, now)) booking,
    ];
    // Somebody who does not know would come for nothing.
    final lost = [
      for (final booking in day.bookings)
        if (booking.status == SessionStatus.cancelled &&
            booking.byTrainer &&
            sameDay(booking.startsAt, now))
          booking,
    ];
    final shown = today.isNotEmpty ? today : ahead.take(1).toList();
    final name = firstName(desk.person.displayName);
    final next = ahead.isEmpty
        ? ''
        : l10n.nextSessionWith(ahead.first.trainerName);
    return PageFrame(
      tab: true,
      eyebrow: desk.centerName,
      title: greeting(l10n, now, name),
      lead: [
        if (desk.branchName.isNotEmpty) '${desk.branchName}.',
        if (next.isNotEmpty) next,
      ].join(' '),
      onRefresh: onRefresh,
      actions: [
        if (shown.isEmpty)
          PrimaryButton(label: l10n.seeOpenHours, onPressed: onSchedule),
      ],
      children: [
        if (shown.isEmpty) ...[
          Text(l10n.noSessionToday, style: rowTitle),
          const SizedBox(height: 16),
        ],
        for (final booking in lost)
          BookingRow(
            booking: booking,
            title: booking.trainerName,
            sub: l10n.trainerCancelled(firstName(booking.trainerName)),
            onTap: () => onBooking(booking),
          ),
        for (final booking in shown)
          BookingRow(
            booking: booking,
            title: booking.trainerName,
            sub: sameDay(booking.startsAt, now)
                ? l10n.today
                : dates.day(booking.startsAt),
            onTap: () => onBooking(booking),
          ),
        if (day.home.soloCount > 0) ...[
          SectionLabel(l10n.todaysSolo),
          RecordRow(
            isHour: false,
            lead: '${day.home.soloCount}',
            title: l10n.trainAlone,
            sub: day.home.soloFinished
                ? l10n.done
                : l10n.startsWith(titled(day.home.soloFirst)),
            trailing: RowNote(l10n.openIt, color: AppColors.lime),
            onTap: onSolo,
          ),
        ],
        _balance(context),
        if (shown.isNotEmpty)
          LinkRow(
            title: l10n.openHours,
            sub: day.hours.isEmpty
                ? l10n.noOpenHours
                : l10n.dayOpenCount(
                    dates.weekday(day.hours.first.startsAt),
                    day.hours
                        .where(
                          (row) =>
                              sameDay(row.startsAt, day.hours.first.startsAt),
                        )
                        .length,
                  ),
            onTap: onSchedule,
          ),
        LinkRow(
          title: l10n.updates,
          sub: l10n.updatesSub,
          trailing: day.unread == 0
              ? null
              : RowNote(l10n.newCount(day.unread), color: AppColors.lime),
          onTap: onUpdates,
        ),
      ],
    );
  }

  Widget _balance(BuildContext context) {
    final l10n = context.l10n;
    final balance = day.balance;
    final trainer = _trainer(l10n, day.trainerName);
    final until = context.dates.dateOf(balance.validUntil);
    final low = balance.isLow && !day.lowClosed;
    return LinkRow(
      title: balanceTitle(l10n, balance),
      sub: !balance.started
          ? l10n.noOpeningBalance(trainer)
          : balance.left < 0
          ? l10n.canStillBook
          : low
          ? l10n.trainerKnowsToo(trainer)
          : until.isEmpty
          ? l10n.seeChanges
          : l10n.validUntil(until),
      trailing: low
          ? TextButton(
              onPressed: onCloseLow,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
                minimumSize: const Size(48, 48),
              ),
              child: Text(l10n.close),
            )
          : null,
      onTap: onBalance,
    );
  }
}

/// "Good morning, Maya", by the phone's clock.
String greeting(AppLocalizations l10n, DateTime now, String name) =>
    now.hour < 11
    ? l10n.goodMorning(name)
    : now.hour < 18
    ? l10n.goodAfternoon(name)
    : l10n.goodEvening(name);

/// The word at the end of a session on a Today page.
Widget homeChip(BuildContext context, HomeSession session) {
  final l10n = context.l10n;
  if (session.cover && session.status == SessionStatus.confirmed) {
    return WordChip(label: l10n.chipCover, icon: Icons.swap_horiz);
  }
  if (session.coming && session.status == SessionStatus.confirmed) {
    return WordChip(
      label: l10n.chipComing,
      icon: Icons.check_circle_outline,
      color: AppColors.lime,
    );
  }
  return StatusChip(status: session.status);
}
