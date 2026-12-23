import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'session_controller.dart';
import 'sign_in_buttons.dart';

/// Managers and centers register only in a build made for a center:
/// `--dart-define=SHOW_CENTER_ROLES=true`.
const showCenterRoles = bool.fromEnvironment('SHOW_CENTER_ROLES');

enum AccountChoice { client, soloTrainer, trainer, manager, center }

class RegisterChoiceScreen extends StatelessWidget {
  const RegisterChoiceScreen({
    required this.onChoice,
    this.centerRoles = showCenterRoles,
    this.email = '',
    this.onSignOut,
    super.key,
  });

  final ValueChanged<AccountChoice> onChoice;

  /// Set for somebody who signed in and has no account yet.
  final String email;
  final VoidCallback? onSignOut;
  final bool centerRoles;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.createAccount,
      lead: email.isEmpty ? l10n.chooseUse : l10n.newcomerLead(email),
      actions: [
        if (onSignOut != null)
          TextLink(label: l10n.signOut, onPressed: onSignOut),
      ],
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
  late final _account = NewAccount(widget.session);

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final problem = _account.problem(context.l10n);
    if (problem != null) return refuse(problem);
    await act(
      () => widget.session.register(
        account: _account.account,
        displayName: _account.displayName,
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
        NameField(controller: _account.name, label: l10n.name),
        ..._account.credentials,
      ],
    );
  }
}
