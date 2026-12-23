import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A booking status. The label and the icon both carry the meaning.
enum SessionStatus {
  requested,
  confirmed,
  declined,
  cancelled,
  completed,
  lateCancelled,
  noShow,

  /// A status this version of the app does not know yet.
  unknown;

  static SessionStatus fromApi(String? raw) => switch (raw) {
    'requested' => requested,
    'confirmed' => confirmed,
    'declined' => declined,
    'cancelled' => cancelled,
    'completed' => completed,
    'late_cancelled' => lateCancelled,
    'no_show' => noShow,
    _ => unknown,
  };
}

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final SessionStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      SessionStatus.requested => ('Requested', Icons.schedule, AppColors.muted),
      SessionStatus.confirmed => (
        'Confirmed',
        Icons.check_circle_outline,
        AppColors.lime,
      ),
      SessionStatus.declined => ('Declined', Icons.block, AppColors.clay),
      SessionStatus.cancelled => ('Cancelled', Icons.close, AppColors.muted),
      SessionStatus.completed => ('Completed', Icons.task_alt, AppColors.paper),
      SessionStatus.lateCancelled => (
        'Late cancel',
        Icons.timer_off_outlined,
        AppColors.clay,
      ),
      SessionStatus.noShow => (
        'No-show',
        Icons.person_off_outlined,
        AppColors.clay,
      ),
      SessionStatus.unknown => (
        'Update the app',
        Icons.help_outline,
        AppColors.muted,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
