import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';

/// First screen. Register and log in both start here.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    required this.onLogIn,
    required this.onCreateAccount,
    super.key,
  });

  final VoidCallback onLogIn;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: 'Weekset',
      title: l10n.welcomeTitle,
      lead: l10n.welcomeLead,
      actions: [
        PrimaryButton(label: l10n.continueWithEmail, onPressed: onLogIn),
        CardButton(label: l10n.createAccount, onPressed: onCreateAccount),
        Text(l10n.trainerSendsInvite, style: rowQuiet),
      ],
    );
  }
}
