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
import 'sign_in_buttons.dart';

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
  late final _account = NewAccount(widget.session);
  bool _refused = false;

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  /// Google may know the name, and the page then asks for nothing else.
  Future<bool> _signInAnd(Future<void> Function() job) async {
    final done = await act(job);
    final name = widget.session.newcomer?.name ?? '';
    if (mounted && _account.displayName.isEmpty) _account.name.text = name;
    return done;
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
      final problem = _account.problem(context.l10n);
      if (problem != null) return refuse(problem);
    }
    await act(() async {
      try {
        // A second try finds the account that the first one made.
        if (widget.session.profile == null) {
          await widget.session.register(
            account: _account.account,
            displayName: _account.displayName,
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
              if (profile == null && widget.session.newcomer == null)
                PrimaryButton(
                  label: l10n.logIn,
                  onPressed: () {
                    _leave();
                    widget.onLogIn();
                  },
                )
              else
                PrimaryButton(label: l10n.continueLabel, onPressed: _leave),
              if (widget.session.newcomer == null)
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
        final signedOut = profile == null && widget.session.newcomer == null;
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
            if (signedOut) ...[
              ...signInButtons(
                context,
                widget.session,
                busy: busy,
                act: _signInAnd,
              ),
              TextLink(label: l10n.haveAccount, onPressed: widget.onLogIn),
            ],
            TextLink(label: l10n.notNow, onPressed: _leave),
          ],
          children: [
            if (profile == null) ...[
              NameField(controller: _account.name),
              ..._account.credentials,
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
        // They have no account yet. The page that asks for a role is open now.
        if (widget.session.profile == null) return;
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
