import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'login_screen.dart';
import 'session_controller.dart';

/// Managers and centers register only in a build made for a center:
/// `--dart-define=SHOW_CENTER_ROLES=true`.
const showCenterRoles = bool.fromEnvironment('SHOW_CENTER_ROLES');

enum AccountChoice { client, soloTrainer, trainer, manager, center }

class RegisterChoiceScreen extends StatelessWidget {
  const RegisterChoiceScreen({
    required this.onChoice,
    this.centerRoles = showCenterRoles,
    super.key,
  });

  final ValueChanged<AccountChoice> onChoice;
  final bool centerRoles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.createAccount,
      lead: l10n.chooseUse,
      children: [
        for (final (choice, title, detail) in [
          (AccountChoice.client, l10n.roleClient, l10n.roleClientDetail),
          (AccountChoice.soloTrainer, l10n.roleTrainer, l10n.roleTrainerDetail),
          // Only for a center's own build, in English like its screens.
          if (centerRoles) ...const [
            (
              AccountChoice.trainer,
              'Trainer at a center',
              'One branch, many clients',
            ),
            (AccountChoice.manager, 'Manager', 'One center, several branches'),
            (
              AccountChoice.center,
              'Fitness center',
              'You become the super admin now',
            ),
          ],
        ])
          LinkRow(title: title, sub: detail, onTap: () => onChoice(choice)),
      ],
    );
  }
}

class RegisterAccountScreen extends StatefulWidget {
  const RegisterAccountScreen({
    required this.choice,
    required this.session,
    super.key,
  });

  final AccountChoice choice;
  final SessionController session;

  @override
  State<RegisterAccountScreen> createState() => _RegisterAccountScreenState();
}

class _RegisterAccountScreenState extends State<RegisterAccountScreen>
    with Acting {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final problem = accountProblem(
      context.l10n,
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (problem != null) return refuse(problem);
    await act(
      () => widget.session.register(
        email: _email.text.trim(),
        password: _password.text,
        displayName: _name.text.trim(),
        accountType: widget.choice.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.yourAccount,
      lead: l10n.yourAccountLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.createAccount,
          onPressed: busy ? null : _submit,
        ),
      ],
      children: [
        AppTextField(
          label: l10n.name,
          hint: 'Maya Chen',
          controller: _name,
          autofill: AutofillHints.name,
        ),
        const SizedBox(height: 16),
        EmailField(controller: _email),
        const SizedBox(height: 16),
        NewPasswordField(controller: _password),
      ],
    );
  }
}
