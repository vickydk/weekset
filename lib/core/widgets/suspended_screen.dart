import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'page_frame.dart';
import 'primary_button.dart';

/// The only membership is paused. No tabs. With another center open, the app
/// opens that one, so this page has no way there.
class SuspendedScreen extends StatelessWidget {
  const SuspendedScreen({
    required this.centerName,
    required this.onSignOut,
    super.key,
  });

  final String centerName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: centerName,
      title: l10n.membershipPaused,
      lead: l10n.membershipPausedLead(centerName),
      actions: [PrimaryButton(label: l10n.signOut, onPressed: onSignOut)],
    );
  }
}
