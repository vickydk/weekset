import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_chip.dart';
import '../inbox/inbox.dart';
import '../schedule/booking_row.dart';
import '../schedule/client/session_page.dart';
import '../schedule/trainer/requests.dart';
import '../schedule/trainer/trainer_session.dart';
import '../schedule/trainer/trainer_week.dart';
import 'client_home.dart';
import 'home.dart';

/// The trainer's Today: who waits for an answer, then who trains.
class TrainerToday extends StatelessWidget {
  const TrainerToday({required this.desk, required this.onHours, super.key});

  final Desk desk;
  final VoidCallback onHours;

  @override
  Widget build(BuildContext context) {
    Widget byId(String id) => SessionById(
      desk: desk,
      id: id,
      builder: (booking) => TrainerSessionPage(desk: desk, booking: booking),
    );
    return Loader(
      tab: true,
      listen: desk.changes,
      load: () async {
        final (home, notices) = await (
          loadHome(desk.api),
          loadNotices(desk.api),
        ).wait;
        return (home, notices.where((row) => !row.read).length);
      },
      builder: (context, data, reload) => TrainerTodayView(
        desk: desk,
        home: data.$1,
        unread: data.$2,
        onRefresh: reload,
        onHours: onHours,
        onRequest: (request) => open<void>(
          context,
          request.kind == 'series'
              ? FixedWeekRequestPage(desk: desk, request: request)
              : byId(request.id),
        ),
        onSession: (session) => open<void>(context, byId(session.id)),
        onWeek: () => open<void>(context, TrainerWeekPage(desk: desk)),
        onUpdates: () => open<void>(context, InboxPage(desk: desk)),
      ),
    );
  }
}

class TrainerTodayView extends StatelessWidget {
  const TrainerTodayView({
    required this.desk,
    required this.home,
    required this.onHours,
    required this.onRequest,
    required this.onSession,
    required this.onWeek,
    required this.onUpdates,
    this.unread = 0,
    this.onRefresh,
    super.key,
  });

  final Desk desk;
  final Home home;
  final int unread;
  final VoidCallback onHours;
  final ValueChanged<HomeRequest> onRequest;
  final ValueChanged<HomeSession> onSession;
  final VoidCallback onWeek;
  final VoidCallback onUpdates;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asked = {for (final row in home.requests) row.id};
    final sessions = [
      for (final row in home.sessions)
        if (!asked.contains(row.id)) row,
    ];
    final empty = home.requests.isEmpty && sessions.isEmpty;
    return PageFrame(
      tab: true,
      eyebrow: desk.place,
      title: l10n.personsDay(firstName(desk.person.displayName)),
      lead: sessions.isEmpty
          ? l10n.noOneBooked
          : l10n.sessionsToday(sessions.length),
      onRefresh: onRefresh,
      actions: [
        if (empty) PrimaryButton(label: l10n.setHours, onPressed: onHours),
      ],
      children: [
        if (empty) ...[
          Text(l10n.publishHint, style: rowQuiet),
          const SizedBox(height: 16),
        ],
        for (final session in sessions)
          RecordRow(
            lead: hourOf(session.startsAt),
            title: session.clientName,
            sub: switch (session.status) {
              _ when session.cover => l10n.coverOnce,
              SessionStatus.confirmed when session.coming => l10n.saidComing,
              SessionStatus.confirmed
                  when !desk.now().isBefore(session.startsAt) =>
                l10n.didTheyTrain,
              SessionStatus.confirmed => l10n.noAnswerYet,
              SessionStatus.completed => l10n.logged,
              _ => '',
            },
            trailing: homeChip(context, session),
            onTap: () => onSession(session),
          ),
        // A request can be for any day ahead, so it is not part of today.
        if (home.requests.isNotEmpty) ...[
          SectionLabel(l10n.waitingForYou),
          for (final request in home.requests) _request(context, request),
          const SizedBox(height: 16),
        ],
        LinkRow(title: l10n.thisWeek, sub: l10n.bookedSessions, onTap: onWeek),
        LinkRow(
          title: l10n.updates,
          sub: l10n.updatesSub,
          trailing: unread == 0
              ? null
              : RowNote(l10n.newCount(unread), color: AppColors.lime),
          onTap: onUpdates,
        ),
      ],
    );
  }

  Widget _request(BuildContext context, HomeRequest request) {
    final l10n = context.l10n;
    final dates = context.dates;
    final first = request.dates.isEmpty ? null : request.dates.first;
    final from = request.from;
    return RecordRow(
      lead: first == null ? '' : hourOf(first),
      title: request.clientName,
      sub: request.kind == 'series'
          ? l10n.fixedWeekDates(request.dates.length)
          : from != null
          ? l10n.moveFrom(dates.moment(from))
          : first == null || sameDay(first, desk.now())
          ? l10n.confirmOrDecline
          : dates.day(first),
      trailing: const StatusChip(status: SessionStatus.requested),
      onTap: () => onRequest(request),
    );
  }
}
