import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import 'login_screen.dart';
import 'session_controller.dart';

/// Google and Apple, where this build has them. [act] shows a problem on the
/// page.
List<Widget> signInButtons(
  BuildContext context,
  SessionController session, {
  required bool busy,
  required Future<bool> Function(Future<void> Function() job) act,
}) => [
  if (session.signIn.hasGoogle)
    CardButton(
      label: context.l10n.continueWithGoogle,
      onPressed: busy ? null : () => act(session.continueWithGoogle),
    ),
  if (session.signIn.hasApple)
    CardButton(
      label: context.l10n.continueWithApple,
      onPressed: busy ? null : () => act(session.continueWithApple),
    ),
];

/// The name, email and password of a new account. Somebody who is signed in
/// already is asked only for a name.
class NewAccount {
  NewAccount(this.session)
    : name = TextEditingController(text: session.newcomer?.name ?? '');

  final SessionController session;
  final TextEditingController name;
  final email = TextEditingController();
  final password = TextEditingController();

  bool get _signedIn => session.newcomer != null;

  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
  }

  String get displayName => name.text.trim();

  EmailAccount? get account =>
      _signedIn ? null : (email: email.text.trim(), password: password.text);

  /// What is wrong with the fields, or null.
  String? problem(AppLocalizations l10n) => displayName.isEmpty
      ? l10n.enterName
      : _signedIn
      ? null
      : accountProblem(l10n, email: email.text, password: password.text);

  List<Widget> get credentials => [
    if (!_signedIn) ...[
      const SizedBox(height: 16),
      EmailField(controller: email),
      const SizedBox(height: 16),
      NewPasswordField(controller: password),
    ],
  ];
}

class NameField extends StatelessWidget {
  const NameField({
    required this.controller,
    this.label,
    this.hint = 'Maya Chen',
    super.key,
  });

  final TextEditingController controller;
  final String? label;
  final String hint;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label ?? context.l10n.yourName,
    hint: hint,
    controller: controller,
    autofill: AutofillHints.name,
  );
}
