import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/session_balance.dart';

/// The number on the client's Home. Tapping it opens the history.
class BalanceCard extends StatelessWidget {
  const BalanceCard({required this.balance, required this.onOpen, super.key});

  final SessionBalance balance;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      balance.leftLabel,
                      style: const TextStyle(
                        color: AppColors.paper,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      balance.validLabel.isEmpty
                          ? 'See every change'
                          : balance.validLabel,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
