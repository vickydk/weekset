import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/desk.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../client/domain/invite_text.dart';
import '../client/domain/trainer_invite.dart';
import 'auth_api.dart';
import 'login_screen.dart';
import 'session_controller.dart';

/// Opens a trainer's invite: for a new person, for a client who has an account,
/// and for somebody who cannot use it.
class JoinTrainerPage extends StatefulWidget {
  const JoinTrainerPage({
    required this.session,
    required this.token,
    required this.onLogIn,
    required this.onHaveCode,
    super.key,
  });

  final SessionController session;
  final String token;
  final VoidCallback onLogIn;
  final VoidCallback onHaveCode;

  @override
  State<JoinTrainerPage> createState() => _JoinTrainerPageState();
}

class _JoinTrainerPageState extends State<JoinTrainerPage> with Acting {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _refused = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _leave() => widget.session.openInvite(null);

  Future<TrainerInvite?> _load() async {
    try {
      return await widget.session.api.previewTrainerInvite(widget.token);
    } on AuthException catch (err) {
      if (err.status == 400 || err.status == 404) return null;
      rethrow;
    }
  }

  Future<void> _join(TrainerInvite invite) async {
    if (widget.session.profile == null) {
      final problem = accountProblem(
        context.l10n,
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (problem != null) return refuse(problem);
    }
    await act(() async {
      try {
        // A second try finds the account that the first one made.
        if (widget.session.profile == null) {
          await widget.session.register(
            email: _email.text.trim(),
            password: _password.text,
            displayName: _name.text.trim(),
            accountType: 'client',
          );
        }
        await widget.session.joinTrainer(invite);
      } on AuthException catch (err) {
        _refused = err.code.startsWith('invite_');
        rethrow;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader<(TrainerInvite?,)>(
      load: () async => (await _load(),),
      builder: (context, data, reload) {
        final invite = data.$1;
        final profile = widget.session.profile;
        if (invite == null || _refused) {
          return PageFrame(
            title: l10n.askNewLink,
            lead: '${l10n.inviteUsed}\n\n${l10n.inviteUsedNext}',
            actions: [
              if (profile == null)
                PrimaryButton(
                  label: l10n.logIn,
                  onPressed: () {
                    _leave();
                    widget.onLogIn();
                  },
                )
              else
                PrimaryButton(label: l10n.continueLabel, onPressed: _leave),
              CardButton(
                label: l10n.haveCode,
                onPressed: () {
                  _leave();
                  widget.onHaveCode();
                },
              ),
            ],
          );
        }
        if (profile != null && profile.accountType != 'client') {
          return PageFrame(
            title: l10n.staffAccount,
            lead: '${l10n.onlyClientJoins}\n\n${l10n.onlyClientJoinsNext}',
            actions: [
              PrimaryButton(
                label: l10n.signOut,
                onPressed: widget.session.signOut,
              ),
              CardButton(label: l10n.keepAccount, onPressed: _leave),
            ],
          );
        }
        final name = firstName(invite.trainerName);
        return PageFrame(
          eyebrow: invite.workplaceName,
          title: l10n.joinTrainer(invite.trainerName),
          lead: profile == null
              ? l10n.joinTrainerLead(name)
              : l10n.joinTrainerConfirm(name),
          error: error,
          actions: [
            PrimaryButton(
              label: l10n.joinTrainer(name),
              onPressed: busy ? null : () => _join(invite),
            ),
            if (profile == null)
              TextLink(label: l10n.haveAccount, onPressed: widget.onLogIn),
            TextLink(label: l10n.notNow, onPressed: _leave),
          ],
          children: [
            if (profile == null) ...[
              AppTextField(
                label: l10n.yourName,
                hint: 'Maya Chen',
                controller: _name,
                autofill: AutofillHints.name,
              ),
              const SizedBox(height: 16),
              EmailField(controller: _email),
              const SizedBox(height: 16),
              NewPasswordField(controller: _password),
            ],
          ],
        );
      },
    );
  }
}

/// A code from a trainer's message, or from a center.
class CodeScreen extends StatefulWidget {
  const CodeScreen({required this.session, super.key});

  final SessionController session;

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> with Acting {
  final _code = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final token = trainerInviteIn(_code.text);
    if (token != null) {
      widget.session.openInvite(token);
      return;
    }
    final code = _code.text.trim();
    if (code.isEmpty) return refuse(context.l10n.enterCode);
    await act(() async {
      if (widget.session.profile == null) {
        await widget.session.login(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
      await widget.session.acceptCode(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final signedOut = widget.session.profile == null;
    return PageFrame(
      title: l10n.joinWithCode,
      lead: l10n.joinWithCodeLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.join, onPressed: busy ? null : _submit),
        TextLink(
          label: signedOut ? l10n.backToLogIn : l10n.back,
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
      children: [
        AppTextField(
          label: l10n.inviteCode,
          hint: l10n.pasteCode,
          controller: _code,
          maxLines: 4,
        ),
        if (signedOut) ...[
          const SizedBox(height: 16),
          Text(l10n.centerCodeNeedsLogin, style: rowQuiet),
          const SizedBox(height: 16),
          EmailField(controller: _email),
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.password,
            hint: l10n.password,
            controller: _password,
            obscureText: true,
          ),
        ],
      ],
    );
  }
}
