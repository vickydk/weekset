import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../balance/balance.dart';
import '../balance/trainer_balance.dart';
import '../profile/goal_page.dart';
import '../progress/history_page.dart';
import '../progress/progress.dart';
import '../progress/progress_pages.dart';
import '../schedule/booking_row.dart';
import '../schedule/domain/booking.dart';
import '../schedule/trainer/trainer_session.dart';
import '../solo/assign_solo.dart';

/// Everything the trainer needs about one client.
class ClientDetail {
  const ClientDetail({
    required this.name,
    required this.balance,
    required this.profile,
    required this.exercises,
    required this.upcoming,
    required this.recent,
  });

  final String name;
  final Balance balance;
  final TrainingProfile profile;
  final List<ExerciseProgress> exercises;
  final List<Booking> upcoming;
  final List<Booking> recent;
}

class ClientPage extends StatelessWidget {
  const ClientPage({
    required this.desk,
    required this.clientId,
    required this.name,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String name;

  Future<ClientDetail> _load() async {
    final now = desk.now();
    final from = now.subtract(const Duration(hours: 12));
    final path = '/v1/clients/$clientId';
    final (client, balance, profile, exercises, bookings) = await (
      desk.api.get(path),
      desk.api.get('$path/balance'),
      desk.api.get('$path/training-profile'),
      loadProgress(desk.api, clientId),
      loadBookings(desk.api, from, from.add(const Duration(days: 14))),
    ).wait;
    return ClientDetail(
      name: client['name'] as String? ?? name,
      balance: Balance.fromJson(balance),
      profile: TrainingProfile.fromJson(profile),
      exercises: exercises,
      upcoming: [
        for (final booking in bookings)
          if (booking.clientId == clientId && booking.isOpen) booking,
      ],
      recent: [
        for (final row in rowsOf(client, 'recent')) Booking.fromJson(row),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Loader(
    listen: desk.changes,
    load: _load,
    builder: (context, client, reload) => ClientView(
      client: client,
      onRefresh: reload,
      onBalance: () => open<void>(
        context,
        TrainerBalancePage(desk: desk, clientId: clientId),
      ),
      onGoal: () => open<void>(
        context,
        GoalPage(desk: desk, clientId: clientId, otherName: client.name),
      ),
      onProgress: () => open<void>(
        context,
        ClientProgressPage(
          desk: desk,
          clientId: clientId,
          clientName: client.name,
        ),
      ),
      onSolo: () => open<void>(
        context,
        AssignSoloPage(desk: desk, clientId: clientId, clientName: client.name),
      ),
      onBooking: (booking) =>
          open<void>(context, TrainerSessionPage(desk: desk, booking: booking)),
      onRecent: (booking) =>
          open<void>(context, ReadSessionPage(desk: desk, booking: booking)),
    ),
  );
}

class ClientView extends StatelessWidget {
  const ClientView({
    required this.client,
    required this.onBalance,
    required this.onGoal,
    required this.onProgress,
    required this.onSolo,
    required this.onBooking,
    required this.onRecent,
    this.onRefresh,
    super.key,
  });

  final ClientDetail client;
  final VoidCallback onBalance;
  final VoidCallback onGoal;
  final VoidCallback onProgress;
  final VoidCallback onSolo;
  final ValueChanged<Booking> onBooking;
  final ValueChanged<Booking> onRecent;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final until = dates.dateOf(client.balance.validUntil);
    final fixed = client.upcoming.where((row) => row.seriesId.isNotEmpty);
    final days = {for (final row in fixed) row.startsAt.weekday}.toList()
      ..sort();
    final profile = client.profile;
    return PageFrame(
      eyebrow: l10n.roleClient,
      title: client.name,
      lead: fixed.isEmpty
          ? l10n.noFixedWeek
          : l10n.fixedWeekOn(
              [for (final day in days) dates.shortWeekday(day)].join(', '),
              fixed.first.time,
            ),
      onRefresh: onRefresh,
      actions: [CardButton(label: l10n.assignSolo, onPressed: onSolo)],
      children: [
        LinkRow(
          title: balanceTitle(l10n, client.balance),
          sub: !client.balance.started
              ? l10n.setOpening
              : until.isEmpty
              ? l10n.seeChanges
              : l10n.validUntil(until),
          onTap: onBalance,
        ),
        LinkRow(
          title: l10n.goalAndLimits,
          sub: profile.limits.isNotEmpty
              ? profile.limits
              : profile.goal.isNotEmpty
              ? profile.goal
              : l10n.nothingWritten,
          onTap: onGoal,
        ),
        LinkRow(
          title: l10n.progress,
          sub: client.exercises.isEmpty
              ? l10n.noExercises
              : l10n.bestOf(
                  client.exercises.first.name,
                  dates.number(client.exercises.first.best),
                ),
          onTap: client.exercises.isEmpty ? null : onProgress,
        ),
        if (client.upcoming.isNotEmpty) SectionLabel(l10n.upcoming),
        for (final booking in client.upcoming)
          BookingRow(
            booking: booking,
            title: dates.day(booking.startsAt),
            sub: booking.seriesId.isEmpty ? '' : l10n.fixedWeek,
            onTap: () => onBooking(booking),
          ),
        if (client.recent.isNotEmpty) SectionLabel(l10n.recentSessions),
        for (final booking in client.recent)
          BookingRow(
            booking: booking,
            title: dates.day(booking.startsAt),
            sub: '',
            onTap: booking.hasLog ? () => onRecent(booking) : null,
          ),
      ],
    );
  }
}
