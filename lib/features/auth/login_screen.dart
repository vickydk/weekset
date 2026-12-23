import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'auth_api.dart';
import 'session_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.session, required this.onForgot, super.key});

  final SessionController session;
  final VoidCallback onForgot;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with Acting {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    var wrong = false;
    await act(() async {
      try {
        await widget.session.login(
          email: _email.text.trim(),
          password: _password.text,
        );
      } on AuthException catch (err) {
        wrong = err.status == 401;
        rethrow;
      }
    });
    if (wrong && mounted) refuse(context.l10n.wrongLogin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.logIn,
      lead: l10n.logInLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.logIn, onPressed: busy ? null : _submit),
        TextLink(label: l10n.forgotPassword, onPressed: widget.onForgot),
      ],
      children: [
        AutofillGroup(
          child: Column(
            children: [
              EmailField(controller: _email),
              const SizedBox(height: 16),
              AppTextField(
                label: l10n.password,
                hint: l10n.password,
                controller: _password,
                obscureText: true,
                autofill: AutofillHints.password,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class EmailField extends StatelessWidget {
  const EmailField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: context.l10n.email,
    hint: 'maya@harbor.club',
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    autofill: AutofillHints.email,
  );
}

class NewPasswordField extends StatelessWidget {
  const NewPasswordField({required this.controller, this.label, super.key});

  final TextEditingController controller;
  final String? label;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label ?? context.l10n.password,
    hint: context.l10n.passwordHint,
    controller: controller,
    obscureText: true,
    autofill: AutofillHints.newPassword,
  );
}

/// What is wrong with a new account's fields, or null.
String? accountProblem(
  AppLocalizations l10n, {
  required String email,
  required String password,
  String? name,
}) {
  if (name != null && name.trim().isEmpty) return l10n.enterName;
  if (!email.contains('@')) return l10n.checkEmail;
  if (password.length < 8) return l10n.passwordTooShort;
  return null;
}
