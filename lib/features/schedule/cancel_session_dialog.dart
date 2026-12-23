import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/status_chip.dart';
import 'client_week.dart';

/// What a cancel would do now. The API decides it with its own clock.
class CancelPreview {
  const CancelPreview({
    required this.late,
    required this.counts,
    required this.cutoffHours,
  });

  final bool late;
  final bool counts;
  final int cutoffHours;

  factory CancelPreview.fromJson(Map<String, dynamic> json) {
    return CancelPreview(
      late: json['late'] as bool? ?? false,
      counts: json['counts'] as bool? ?? false,
      cutoffHours: json['cancel_cutoff_hours'] as int? ?? 0,
    );
  }
}

/// The client reads whether the session counts before it is cancelled. Pops
/// true to cancel it.
class CancelSessionDialog extends StatelessWidget {
  const CancelSessionDialog({
    required this.booking,
    required this.preview,
    super.key,
  });

  final WeekBooking booking;
  final CancelPreview preview;

  bool get _isRequest => booking.status == SessionStatus.requested;

  String get _effect {
    if (_isRequest) return 'Your PT has not confirmed it. It will not count.';
    if (!preview.late) return 'This session will not count.';
    final late = 'It starts in less than ${preview.cutoffHours} hours.';
    return preview.counts
        ? '$late This session will count.'
        : '$late This session will not count.';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      scrollable: true,
      title: Text(
        _isRequest ? 'Cancel this request?' : 'Cancel this session?',
        style: const TextStyle(color: AppColors.paper),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${booking.day} ${booking.time}'.trim(),
            style: const TextStyle(color: AppColors.paper, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            _effect,
            style: TextStyle(
              color: preview.counts ? AppColors.clay : AppColors.muted,
              fontSize: 16,
            ),
          ),
          if (booking.seriesId.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text(
              'The other weeks stay.',
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
          ],
        ],
      ),
      actions: [
        PrimaryButton(
          label: _isRequest ? 'Cancel request' : 'Cancel session',
          onPressed: () => Navigator.pop(context, true),
        ),
        SecondaryButton(
          label: 'Keep it',
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
