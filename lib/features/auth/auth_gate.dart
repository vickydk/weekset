import 'package:flutter/material.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/locked_screen.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/suspended_screen.dart';
import '../../core/widgets/week_mark.dart';
import '../center/center_register_screen.dart';
import '../people/people_screen.dart';
import '../shell/role_shell.dart';
import '../trainer/presentation/trainer_register_screen.dart';

export '../shell/role_shell.dart' show RoleShell;
import 'login_screen.dart';
import 'register_screen.dart';
import 'reset_screen.dart';
import 'session_controller.dart';
import 'welcome_screen.dart';

enum _Step { welcome, login, reset, choices, account, trainer, center, code }

/// Chooses welcome, locked, suspended, or the role shell from /v1/me.
class AuthGate extends StatefulWidget {
  const AuthGate({required this.session, super.key});

  final SessionController session;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  _Step _step = _Step.welcome;
  AccountChoice? _choice;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.session,
      builder: (context, _) {
        final session = widget.session;
        if (session.gate == Gate.loading) {
          return const Scaffold(body: Center(child: WeekMark()));
        }
        if (session.gate == Gate.offline) {
          return OfflineScreen(onRetry: session.restore);
        }
        if (session.gate == Gate.locked) {
          if (_step == _Step.code) {
            return AcceptCodeScreen(
              session: session,
              onBack: () => setState(() => _step = _Step.welcome),
            );
          }
          return LockedScreen(
            onHaveCode: () => setState(() => _step = _Step.code),
            onSignOut: () {
              setState(() => _step = _Step.welcome);
              session.signOut();
            },
          );
        }
        if (session.gate == Gate.suspended) {
          return SuspendedScreen(
            centerName: session.profile?.memberships.first.centerName ?? '',
            onSignOut: session.signOut,
          );
        }
        if (session.gate == Gate.shell) {
          // Signing out leads to the log in form, not back to a finished one.
          _step = _Step.login;
          return RoleShell(session: session);
        }
        return switch (_step) {
          _Step.welcome => WelcomeScreen(
            onLogIn: () => setState(() => _step = _Step.login),
            onCreateAccount: () => setState(() => _step = _Step.choices),
          ),
          _Step.login => LoginScreen(
            session: session,
            onBack: () => setState(() => _step = _Step.welcome),
            onForgot: () => setState(() => _step = _Step.reset),
          ),
          _Step.reset => ResetPasswordScreen(
            api: session.api,
            onBack: () => setState(() => _step = _Step.login),
          ),
          _Step.choices => RegisterChoiceScreen(
            onBack: () => setState(() => _step = _Step.welcome),
            onChoice: (choice) => setState(() {
              _choice = choice;
              _step = switch (choice.type) {
                'solo_trainer' => _Step.trainer,
                'center' => _Step.center,
                _ => _Step.account,
              };
            }),
          ),
          _Step.account => RegisterAccountScreen(
            choice: _choice!,
            session: session,
          ),
          _Step.trainer => TrainerRegisterScreen(
            session: session,
            onBack: () => setState(() => _step = _Step.choices),
          ),
          _Step.center => CenterRegisterScreen(session: session),
          _Step.code => AcceptCodeScreen(session: session),
        };
      },
    );
  }
}

/// The API did not answer at start. The session is kept.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          child: Column(
            children: [
              const EmptyState(
                title: 'No connection',
                message:
                    'You are still signed in. Your week loads once '
                    'Weekset can be reached.',
              ),
              const Spacer(),
              PrimaryButton(label: 'Try again', onPressed: onRetry),
            ],
          ),
        ),
      ),
    );
  }
}
