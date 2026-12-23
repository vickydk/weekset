import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../domain/session_balance.dart';

/// Sessions left and every change, newest first. The PT and the client read
/// the same rows. Only the PT gets the buttons.
class BalanceView extends StatelessWidget {
  const BalanceView({
    required this.balance,
    this.rules = '',
    this.onStart,
    this.onAdd,
    this.onCorrect,
    this.onValidUntil,
    this.onReport,
    super.key,
  });

  final SessionBalance balance;

  /// The cancel rule in the client's words.
  final String rules;
  final VoidCallback? onStart;
  final VoidCallback? onAdd;
  final VoidCallback? onCorrect;
  final VoidCallback? onValidUntil;
  final ValueChanged<BalanceEntry>? onReport;

  @override
  Widget build(BuildContext context) {
    const quiet = TextStyle(color: AppColors.muted, fontSize: 14);
    if (!balance.started) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          EmptyState(
            title: 'No balance yet',
            message: onStart == null
                ? 'Your PT has not entered your sessions.'
                : 'Enter the sessions this client has left now.',
          ),
          if (onStart != null) ...[
            const SizedBox(height: 16),
            PrimaryButton(label: 'Start the balance', onPressed: onStart),
          ],
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(
          balance.leftLabel,
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (balance.validLabel.isNotEmpty)
          Text(balance.validLabel, style: quiet),
        if (rules.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(rules, style: quiet),
        ],
        const SizedBox(height: 16),
        if (onAdd != null)
          PrimaryButton(label: 'Add sessions', onPressed: onAdd),
        if (onCorrect != null)
          SecondaryButton(label: 'Correct a mistake', onPressed: onCorrect),
        if (onValidUntil != null)
          SecondaryButton(
            label: balance.validUntil.isEmpty
                ? 'Set a valid-until date'
                : 'Change the valid-until date',
            onPressed: onValidUntil,
          ),
        const SizedBox(height: 8),
        if (onReport != null)
          const Text(
            'Tap a line that looks wrong to tell your PT.',
            style: quiet,
          ),
        for (final entry in balance.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              entry.label,
              style: const TextStyle(color: AppColors.paper, fontSize: 16),
            ),
            subtitle: Text(
              [
                entry.when,
                if (entry.note.isNotEmpty) entry.note,
              ].join('\n'),
              style: quiet,
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  entry.change,
                  style: const TextStyle(
                    color: AppColors.paper,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text('${entry.left} left', style: quiet),
              ],
            ),
            onTap: onReport == null ? null : () => onReport!(entry),
          ),
      ],
    );
  }
}
