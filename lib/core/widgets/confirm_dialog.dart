import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

/// Says what happens before it happens. Pops true to go on.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    required this.title,
    required this.message,
    required this.confirm,
    this.keep = 'Go back',
    super.key,
  });

  final String title;
  final String message;
  final String confirm;
  final String keep;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      scrollable: true,
      title: Text(title, style: const TextStyle(color: AppColors.paper)),
      content: Text(
        message,
        style: const TextStyle(color: AppColors.muted, fontSize: 16),
      ),
      actions: [
        PrimaryButton(
          label: confirm,
          onPressed: () => Navigator.pop(context, true),
        ),
        SecondaryButton(
          label: keep,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}
