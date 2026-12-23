import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/auth_api.dart';
import '../../auth/session_controller.dart';
import '../domain/timezone_guess.dart';

/// A PT starts alone. They land on Today and invite their own clients.
class TrainerRegisterScreen extends StatefulWidget {
  const TrainerRegisterScreen({
    required this.session,
    required this.onBack,
    super.key,
  });

  final SessionController session;
  final VoidCallback onBack;

  @override
  State<TrainerRegisterScreen> createState() => _TrainerRegisterScreenState();
}

class _TrainerRegisterScreenState extends State<TrainerRegisterScreen> {
  final _name = TextEditingController();
  final _workplace = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _timezone = TextEditingController(
    text: timezoneFor(DateTime.now().timeZoneOffset),
  );
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _workplace.dispose();
    _email.dispose();
    _password.dispose();
    _timezone.dispose();
    super.dispose();
  }

  String? _missing() {
    if (_name.text.trim().isEmpty) return 'Enter your name.';
    if (_workplace.text.trim().isEmpty) return 'Enter where you train.';
    if (!_email.text.contains('@')) return 'Check the email.';
    if (_password.text.length < 8) {
      return 'The password needs at least 8 characters.';
    }
    if (_timezone.text.trim().isEmpty) return 'Enter the timezone.';
    return null;
  }

  Future<void> _submit() async {
    final missing = _missing();
    setState(() {
      _error = missing;
      _busy = missing == null;
    });
    if (missing != null) return;
    String? error;
    try {
      final session = await widget.session.api.openWorkspace(
        email: _email.text.trim(),
        password: _password.text,
        displayName: _name.text.trim(),
        workplaceName: _workplace.text.trim(),
        timezone: _timezone.text.trim(),
      );
      await widget.session.adopt(session);
    } on AuthException catch (err) {
      error = err.message == 'email already in use'
          ? 'This email already has an account. Log in instead.'
          : 'Check the email and the timezone.';
    } on Object {
      error = 'No account yet. Check the connection and try again.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            const Text(
              'Start as a PT',
              style: TextStyle(
                color: AppColors.paper,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'You invite your own clients. No center is needed.',
              style: TextStyle(color: AppColors.muted, fontSize: 16),
            ),
            const SizedBox(height: 24),
            AppTextField(label: 'Name', hint: 'Alex Tan', controller: _name),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Where you train',
              hint: 'Harbor Club',
              controller: _workplace,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Email',
              hint: 'alex@harbor.club',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Password',
              hint: 'At least 8 characters',
              controller: _password,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Timezone',
              hint: 'Asia/Jakarta',
              controller: _timezone,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppColors.clay)),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: _busy ? 'Creating' : 'Create account',
              onPressed: _busy ? null : _submit,
            ),
            TextButton(onPressed: widget.onBack, child: const Text('Back')),
          ],
        ),
      ),
    );
  }
}
