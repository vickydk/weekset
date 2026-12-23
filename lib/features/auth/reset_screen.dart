import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'auth_api.dart';
import 'login_screen.dart';

/// Asks for a reset link. The answer is the same for an unknown email.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({required this.api, super.key});

  final AuthApi api;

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
    if (!_email.text.contains('@')) return refuse(context.l10n.checkEmail);
    final done = await act(() => widget.api.forgot(_email.text.trim()));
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

/// The page behind the link in the email.
class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({
    required this.api,
    required this.token,
    required this.onDone,
    super.key,
  });

  final AuthApi api;
  final String token;
  final VoidCallback onDone;

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> with Acting {
  final _password = TextEditingController();
  bool _saved = false;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.length < 8) {
      return refuse(context.l10n.passwordTooShort);
    }
    final done = await act(
      () => widget.api.resetPassword(
        token: widget.token,
        password: _password.text,
      ),
    );
    if (done && mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: _saved ? l10n.passwordSaved : l10n.newPassword,
      lead: _saved ? l10n.passwordSavedLead : l10n.passwordHint,
      error: error,
      actions: [
        PrimaryButton(
          label: _saved ? l10n.logIn : l10n.savePassword,
          onPressed: busy
              ? null
              : _saved
              ? widget.onDone
              : _submit,
        ),
        if (!_saved)
          TextLink(label: l10n.backToLogIn, onPressed: widget.onDone),
      ],
      children: [if (!_saved) NewPasswordField(controller: _password)],
    );
  }
}
