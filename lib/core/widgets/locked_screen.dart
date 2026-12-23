import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'page_frame.dart';
import 'primary_button.dart';

/// No membership yet. No tabs.
class LockedScreen extends StatelessWidget {
  const LockedScreen({
    required this.onHaveCode,
    required this.onSignOut,
    super.key,
  });

  final VoidCallback onHaveCode;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.accountReady,
      lead: l10n.accountReadyLead,
      actions: [
        PrimaryButton(label: l10n.haveCode, onPressed: onHaveCode),
        CardButton(label: l10n.signOut, onPressed: onSignOut),
      ],
    );
  }
}
