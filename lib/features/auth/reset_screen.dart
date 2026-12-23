import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'login_screen.dart';
import 'sign_in.dart';

/// Asks for a reset link. The answer is the same for an unknown email. The new
/// password is chosen on the web page behind the link.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({required this.signIn, super.key});

  final SignIn signIn;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> with Acting {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!_email.text.contains('@')) return refuse(l10n.checkEmail);
    final done = await act(
      () => widget.signIn.sendReset(_email.text.trim(), l10n.localeName),
    );
    if (done && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final back = TextLink(
      label: l10n.backToLogIn,
      onPressed: () => Navigator.maybePop(context),
    );
    if (_sent) {
      return PageFrame(
        title: l10n.checkYourEmail,
        lead: l10n.resetSentLead,
        actions: [back],
      );
    }
    return PageFrame(
      title: l10n.resetPassword,
      lead: l10n.resetLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.sendResetLink,
          onPressed: busy ? null : _submit,
        ),
        back,
      ],
      children: [EmailField(controller: _email)],
    );
  }
}
