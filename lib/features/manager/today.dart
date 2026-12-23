import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../home/client_home.dart';
import '../home/home.dart';
import 'people.dart';
import 'timetable.dart';
import 'weekly.dart';

/// What is stuck, then who trains. For one branch, or for the whole center.
class StaffToday extends StatelessWidget {
  const StaffToday({required this.desk, required this.onPeople, super.key});

  final Desk desk;
  final VoidCallback onPeople;

  @override
  Widget build(BuildContext context) => Loader(
    tab: true,
    listen: desk.changes,
    load: () => loadHome(desk.api),
    builder: (context, home, reload) => StaffTodayView(
      place: isCenter(desk) ? desk.centerName : desk.place,
      center: isCenter(desk),
      home: home,
      onRefresh: reload,
      onPeople: onPeople,
      onInvite: () => open<void>(
        context,
        InvitePersonPage(
          desk: desk,
          role: isCenter(desk) ? 'manager' : 'trainer',
        ),
      ),
      onWeek: () => open<void>(context, WeeklyPage(desk: desk)),
      onSchedule: () =>
          open<void>(context, TimetableTab(desk: desk, tab: false)),
    ),
  );
}

class StaffTodayView extends StatelessWidget {
  const StaffTodayView({
    required this.place,
    required this.home,
    required this.onPeople,
    required this.onInvite,
    required this.onWeek,
    required this.onSchedule,
    this.center = false,
    this.onRefresh,
    super.key,
  });

  final String place;
  final bool center;
  final Home home;
  final VoidCallback onPeople;
  final VoidCallback onInvite;
  final VoidCallback onWeek;
  final VoidCallback onSchedule;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final noManager = home.emptyCode == 'branch_without_manager';
    final alone = home.branches.where((row) => !row.hasManager);
    final empty =
        home.sessions.isEmpty &&
        home.attention.isEmpty &&
        (home.emptyCode == 'branch_empty' || noManager);
    return PageFrame(
      tab: true,
      eyebrow: place,
      title: 'Today',
      lead: noManager
          ? 'Invite a manager for ${alone.isEmpty ? 'your branch' : alone.first.name}.'
          : empty
          ? 'No one at this branch yet.'
          : center
          ? 'How each branch is doing.'
          : home.attention.isEmpty
          ? 'Nothing is stuck at this branch.'
          : 'What is stuck at this branch.',
      onRefresh: onRefresh,
      actions: [
        if (empty || noManager)
          PrimaryButton(
            label: center ? 'Invite a manager' : 'Invite',
            onPressed: onInvite,
          ),
      ],
      children: [
        for (final row in home.attention)
          LinkRow(
            title: row.code == 'invite_not_accepted' ? row.email : row.name,
            sub: row.code == 'invite_not_accepted'
                ? 'Invite not accepted'
                : 'No trainer assigned',
            trailing: RowNote(
              row.code == 'invite_not_accepted' ? 'Waiting' : 'Assign',
              color: row.code == 'invite_not_accepted'
                  ? AppColors.muted
                  : AppColors.lime,
            ),
            onTap: onPeople,
          ),
        for (final row in home.branches)
          LinkRow(
            title: row.name,
            sub: [
              row.sessions == 1 ? '1 session' : '${row.sessions} sessions',
              if (!row.hasManager) 'no manager',
              if (row.waiting > 0)
                row.waiting == 1 ? '1 request' : '${row.waiting} requests',
              if (row.withoutTrainer > 0)
                row.withoutTrainer == 1
                    ? '1 has no trainer'
                    : '${row.withoutTrainer} have no trainer',
            ].join(' · '),
          ),
        if (home.sessions.isNotEmpty) const SectionLabel('Who trains today'),
        for (final session in home.sessions)
          RecordRow(
            lead: hourOf(session.startsAt),
            title: center && session.branchName.isNotEmpty
                ? session.branchName
                : session.trainerName,
            sub: center && session.branchName.isNotEmpty
                ? '${session.trainerName} · ${session.clientName}'
                : session.clientName,
            trailing: homeChip(context, session),
          ),
        LinkRow(
          title: 'See this week',
          sub: 'Completed, cancelled and missed sessions',
          onTap: onWeek,
        ),
        if (center)
          LinkRow(title: 'Schedule', sub: 'Who trains when', onTap: onSchedule),
      ],
    );
  }
}
