import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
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

/// The word for a status.
String statusWord(AppLocalizations l10n, SessionStatus status) =>
    switch (status) {
      SessionStatus.requested => l10n.statusRequested,
      SessionStatus.confirmed => l10n.statusConfirmed,
      SessionStatus.declined => l10n.statusDeclined,
      SessionStatus.cancelled => l10n.statusCancelled,
      SessionStatus.completed => l10n.statusCompleted,
      SessionStatus.lateCancelled => l10n.statusLateCancel,
      SessionStatus.noShow => l10n.statusNoShow,
      SessionStatus.unknown => l10n.statusUpdateApp,
    };

class StatusChip extends StatelessWidget {
  const StatusChip({required this.status, super.key});

  final SessionStatus status;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      SessionStatus.requested => (Icons.schedule, AppColors.muted),
      SessionStatus.confirmed => (
        Icons.check_circle_outline,
        AppColors.charcoal,
      ),
      SessionStatus.declined => (Icons.block, AppColors.clay),
      SessionStatus.cancelled => (Icons.close, AppColors.muted),
      SessionStatus.completed => (Icons.task_alt, AppColors.paper),
      SessionStatus.lateCancelled => (Icons.timer_off_outlined, AppColors.clay),
      SessionStatus.noShow => (Icons.person_off_outlined, AppColors.clay),
      SessionStatus.unknown => (Icons.help_outline, AppColors.muted),
    };
    return WordChip(
      label: statusWord(context.l10n, status),
      icon: icon,
      color: color,
      filled: status == SessionStatus.confirmed,
    );
  }
}

/// A word and an icon at the end of a row. Both carry the meaning, not only the
/// color.
class WordChip extends StatelessWidget {
  const WordChip({
    required this.label,
    required this.icon,
    this.color = AppColors.muted,
    this.filled = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color color;

  /// The lime pill of a confirmed session.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: filled ? AppColors.lime : AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: filled ? AppColors.lime : AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
