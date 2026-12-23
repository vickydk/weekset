import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'session_controller.dart';
import 'sign_in_buttons.dart';

/// First screen. Register and log in both start here.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    required this.session,
    required this.onLogIn,
    required this.onCreateAccount,
    super.key,
  });

  final SessionController session;
  final VoidCallback onLogIn;
  final VoidCallback onCreateAccount;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> with Acting {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: 'Weekset',
      title: l10n.welcomeTitle,
      lead: l10n.welcomeLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.continueWithEmail,
          onPressed: busy ? null : widget.onLogIn,
        ),
        ...signInButtons(context, widget.session, busy: busy, act: act),
        CardButton(
          label: l10n.createAccount,
          onPressed: busy ? null : widget.onCreateAccount,
        ),
        Text(l10n.trainerSendsInvite, style: rowQuiet),
      ],
    );
  }
}
