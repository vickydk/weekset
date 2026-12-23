import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/session_controller.dart';
import '../../auth/sign_in_buttons.dart';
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
  late final _account = NewAccount(widget.session);
  final _workplace = TextEditingController();
  late final _guess = timezoneFor(
    widget.offset ?? DateTime.now().timeZoneOffset,
  );
  late final _timezone = TextEditingController(text: _guess);

  @override
  void dispose() {
    _account.dispose();
    _workplace.dispose();
    _timezone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final problem = _account.displayName.isEmpty
        ? l10n.enterName
        : _workplace.text.trim().isEmpty
        ? l10n.enterWorkplace
        : _account.problem(l10n) ??
              (_timezone.text.trim().isEmpty ? l10n.enterTimezone : null);
    if (problem != null) return refuse(problem);
    await act(
      () => widget.session.openWorkspace(
        account: _account.account,
        displayName: _account.displayName,
        workplaceName: _workplace.text.trim(),
        timezone: _timezone.text.trim(),
      ),
    );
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
        if (widget.session.newcomer == null)
          TextLink(label: l10n.haveAccount, onPressed: widget.onLogIn),
      ],
      children: [
        NameField(controller: _account.name, hint: 'Alex Rivera'),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.whereYouTrain,
          hint: 'Harbor Club',
          controller: _workplace,
        ),
        ..._account.credentials,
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
