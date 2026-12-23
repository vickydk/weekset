import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../domain/trainer_invite.dart';

/// The client checks the name before the PT is connected to them.
class JoinTrainerView extends StatelessWidget {
  const JoinTrainerView({
    required this.invite,
    required this.onJoin,
    required this.onOther,
    this.error,
    super.key,
  });

  final TrainerInvite invite;

  /// Null while the join is on its way.
  final VoidCallback? onJoin;
  final VoidCallback onOther;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
      children: [
        Text(
          'Join ${invite.trainerName}',
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          invite.workplaceName,
          style: const TextStyle(color: AppColors.paper, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          '${invite.trainerName} becomes your PT. You see their open hours, '
          'and both of you see your sessions.',
          style: const TextStyle(color: AppColors.muted, fontSize: 16),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          Text(
            error!,
            style: const TextStyle(color: AppColors.clay, fontSize: 16),
          ),
        ],
        const SizedBox(height: 24),
        PrimaryButton(
          label: onJoin == null ? 'Joining' : 'Join',
          onPressed: onJoin,
        ),
        SecondaryButton(label: 'Use another code', onPressed: onOther),
      ],
    );
  }
}
