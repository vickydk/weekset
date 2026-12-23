import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/auth_api.dart';
import '../auth/login_screen.dart';
import '../session_log/drafts.dart';

/// Changes only the name. The email and the assignments stay.
class EditNamePage extends StatefulWidget {
  const EditNamePage({required this.desk, super.key});

  final Desk desk;

  @override
  State<EditNamePage> createState() => _EditNamePageState();
}

class _EditNamePageState extends State<EditNamePage> with Acting {
  late final _name = TextEditingController(
    text: widget.desk.person.displayName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return refuse(context.l10n.enterName);
    final done = await act(() async {
      await widget.desk.api.patch('/v1/me', {'display_name': name});
      await widget.desk.account.reload?.call();
    });
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: widget.desk.centerName,
      title: l10n.yourName,
      lead: l10n.emailStays(widget.desk.person.email),
      error: error,
      actions: [
        PrimaryButton(label: l10n.saveName, onPressed: busy ? null : _save),
      ],
      children: [
        AppTextField(
          label: l10n.name,
          hint: 'Maya Chen',
          controller: _name,
          maxLength: 80,
        ),
      ],
    );
  }
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> with Acting {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_next.text.length < 8) return refuse(l10n.passwordTooShort);
    var wrong = false;
    final done = await act(() async {
      try {
        await widget.desk.account.changePassword?.call(
          _current.text,
          _next.text,
        );
      } on AuthException catch (err) {
        wrong = err.code == 'wrong_password';
        rethrow;
      }
    });
    if (!mounted) return;
    if (wrong) return refuse(l10n.wrongPassword);
    if (!done) return;
    say(context, l10n.passwordSaved);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: widget.desk.centerName,
      title: l10n.changePassword,
      lead: l10n.changePasswordLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.savePassword, onPressed: busy ? null : _save),
      ],
      children: [
        AppTextField(
          label: l10n.currentPassword,
          hint: l10n.currentPassword,
          controller: _current,
          obscureText: true,
          autofill: AutofillHints.password,
        ),
        const SizedBox(height: 16),
        NewPasswordField(controller: _next, label: l10n.newPassword),
      ],
    );
  }
}

/// Who sees what, and the way to leave.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trainer = desk.membership.role == 'trainer';
    return PageFrame(
      eyebrow: l10n.profile,
      title: l10n.privacy,
      lead: trainer ? l10n.privacyLeadTrainer : l10n.privacyLeadClient,
      actions: [
        TextLink(
          label: l10n.askDelete,
          ends: true,
          onPressed: () => open<void>(context, DeleteAccountPage(desk: desk)),
        ),
      ],
      children: [
        if (trainer) ...[
          ValueRow(label: l10n.yourAccount, value: l10n.nameAndEmail),
          ValueRow(label: l10n.yourWork, value: l10n.sessionsAndLogs),
        ] else ...[
          ValueRow(label: l10n.workoutNotes, value: l10n.youAndTrainer),
          ValueRow(label: l10n.goalAndLimits, value: l10n.youAndTrainer),
          ValueRow(label: l10n.nameAndEmail, value: l10n.keptForAccount),
        ],
        const SizedBox(height: 8),
        Text(l10n.privacyPhone, style: rowQuiet),
        const SizedBox(height: 8),
        Text(l10n.privacySignIn, style: rowQuiet),
      ],
    );
  }
}

/// A person reads the request first, so nothing is deleted here.
class DeleteAccountPage extends StatefulWidget {
  const DeleteAccountPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> with Acting {
  bool _sent = false;

  Future<void> _send() async {
    final done = await act(
      () => widget.desk.api.post('/v1/me/deletion-request'),
    );
    if (done && mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_sent) {
      return PageFrame(
        eyebrow: l10n.privacy,
        title: l10n.requestSent,
        lead: l10n.deleteSentLead,
        actions: [
          PrimaryButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
    return PageFrame(
      eyebrow: l10n.privacy,
      title: l10n.deleteTitle,
      lead: l10n.deleteLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.sendRequest, onPressed: busy ? null : _send),
        CardButton(
          label: l10n.keepMyAccount,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// Signs out, and asks first when a log never reached the API.
Future<void> signOut(BuildContext context, Desk desk) async {
  if (await hasUnsentDrafts(desk.store) && context.mounted) {
    final sure = await open<bool>(context, const UnsentPage());
    if (sure != true) return;
  }
  await desk.account.signOut?.call();
}

class UnsentPage extends StatelessWidget {
  const UnsentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.signOut,
      title: l10n.unsentTitle,
      lead: l10n.unsentLead,
      actions: [
        PrimaryButton(
          label: l10n.staySignedIn,
          onPressed: () => Navigator.pop(context, false),
        ),
        TextLink(
          label: l10n.signOutAnyway,
          ends: true,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
