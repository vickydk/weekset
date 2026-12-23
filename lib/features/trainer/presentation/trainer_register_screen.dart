import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/login_screen.dart';
import '../../auth/session_controller.dart';
import '../domain/timezone_guess.dart';

/// A trainer starts alone. They land on Today and invite their own clients.
class TrainerRegisterScreen extends StatefulWidget {
  const TrainerRegisterScreen({
    required this.session,
    required this.onLogIn,
    this.offset,
    super.key,
  });

  final SessionController session;
  final VoidCallback onLogIn;

  /// The phone's offset, for a test.
  final Duration? offset;

  @override
  State<TrainerRegisterScreen> createState() => _TrainerRegisterScreenState();
}

class _TrainerRegisterScreenState extends State<TrainerRegisterScreen>
    with Acting {
  final _name = TextEditingController();
  final _workplace = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _guess = timezoneFor(
    widget.offset ?? DateTime.now().timeZoneOffset,
  );
  late final _timezone = TextEditingController(text: _guess);

  @override
  void dispose() {
    _name.dispose();
    _workplace.dispose();
    _email.dispose();
    _password.dispose();
    _timezone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final problem = _name.text.trim().isEmpty
        ? l10n.enterName
        : _workplace.text.trim().isEmpty
        ? l10n.enterWorkplace
        : accountProblem(l10n, email: _email.text, password: _password.text) ??
              (_timezone.text.trim().isEmpty ? l10n.enterTimezone : null);
    if (problem != null) return refuse(problem);
    await act(() async {
      final session = await widget.session.api.openWorkspace(
        email: _email.text.trim(),
        password: _password.text,
        displayName: _name.text.trim(),
        workplaceName: _workplace.text.trim(),
        timezone: _timezone.text.trim(),
      );
      await widget.session.adopt(session);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.roleTrainer,
      title: l10n.startWithClients,
      lead: l10n.startWithClientsLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.createAccount,
          onPressed: busy ? null : _submit,
        ),
        TextLink(label: l10n.haveAccount, onPressed: widget.onLogIn),
      ],
      children: [
        AppTextField(
          label: l10n.yourName,
          hint: 'Alex Rivera',
          controller: _name,
          autofill: AutofillHints.name,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.whereYouTrain,
          hint: 'Harbor Club',
          controller: _workplace,
        ),
        const SizedBox(height: 16),
        EmailField(controller: _email),
        const SizedBox(height: 16),
        NewPasswordField(controller: _password),
        // The phone's offset names the zone in Indonesia. Elsewhere it is typed.
        if (_guess.isEmpty) ...[
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.timezone,
            hint: 'Asia/Jakarta',
            controller: _timezone,
          ),
        ],
      ],
    );
  }
}
