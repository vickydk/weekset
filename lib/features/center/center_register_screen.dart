import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/login_screen.dart';
import '../auth/session_controller.dart';

/// Opens the fitness center, the first branch, and the super-admin membership.
class CenterRegisterScreen extends StatefulWidget {
  const CenterRegisterScreen({required this.session, super.key});

  final SessionController session;

  @override
  State<CenterRegisterScreen> createState() => _CenterRegisterScreenState();
}

class _CenterRegisterScreenState extends State<CenterRegisterScreen>
    with Acting {
  final _center = TextEditingController();
  final _branch = TextEditingController();
  final _timezone = TextEditingController(text: 'Asia/Jakarta');
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _center.dispose();
    _branch.dispose();
    _timezone.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_center.text.trim().isEmpty || _branch.text.trim().isEmpty) {
      return refuse('Enter the center and its first branch.');
    }
    final problem = accountProblem(
      context.l10n,
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (problem != null) return refuse(problem);
    await act(() async {
      final session = await widget.session.api.openCenter(
        email: _email.text.trim(),
        password: _password.text,
        displayName: _name.text.trim(),
        centerName: _center.text.trim(),
        branchName: _branch.text.trim(),
        timezone: _timezone.text.trim(),
      );
      await widget.session.adopt(session);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'Open your center',
      lead: 'This account can invite managers right away.',
      error: error,
      actions: [
        PrimaryButton(label: 'Create center', onPressed: busy ? null : _submit),
      ],
      children: [
        for (final (label, hint, controller) in [
          ('Center', 'Harbor Club', _center),
          ('First branch', 'Downtown', _branch),
          ('Timezone', 'Asia/Jakarta', _timezone),
          ('Your name', 'Ada Park', _name),
        ]) ...[
          AppTextField(label: label, hint: hint, controller: controller),
          const SizedBox(height: 16),
        ],
        EmailField(controller: _email),
        const SizedBox(height: 16),
        NewPasswordField(controller: _password),
      ],
    );
  }
}
