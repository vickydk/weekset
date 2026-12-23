import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/locked_screen.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/suspended_screen.dart';
import '../../core/widgets/week_mark.dart';
import '../center/center_register_screen.dart';
import '../trainer/presentation/trainer_register_screen.dart';
import 'join_screens.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'reset_screen.dart';
import 'session_controller.dart';
import 'welcome_screen.dart';

/// Chooses welcome, an invite, a role, locked, suspended, or the app.
class AuthGate extends StatefulWidget {
  const AuthGate({required this.session, required this.shell, super.key});

  final SessionController session;

  /// The signed-in app.
  final WidgetBuilder shell;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Gate _gate = widget.session.gate;
  late String? _invite = widget.session.invite;

  SessionController get _session => widget.session;

  @override
  void initState() {
    super.initState();
    _session.addListener(_changed);
  }

  @override
  void dispose() {
    _session.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    if (_gate != _session.gate || _invite != _session.invite) {
      // Pages of the old state do not stay on top of the new one.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    setState(() {
      _gate = _session.gate;
      _invite = _session.invite;
    });
  }

  void _logIn() => open<void>(
    context,
    LoginScreen(
      session: _session,
      onForgot: () =>
          open<void>(context, ResetPasswordScreen(signIn: _session.signIn)),
    ),
  );

  void _code() => open<void>(context, CodeScreen(session: _session));

  void _register() => open<void>(
    context,
    RegisterChoiceScreen(onChoice: _choose),
  );

  void _choose(AccountChoice choice) => open<void>(context, switch (choice) {
    AccountChoice.soloTrainer => TrainerRegisterScreen(
      session: _session,
      onLogIn: _logIn,
    ),
    AccountChoice.center => CenterRegisterScreen(session: _session),
    _ => RegisterAccountScreen(choice: choice, session: _session),
  });

  @override
  Widget build(BuildContext context) {
    if (_gate == Gate.loading) {
      return const Scaffold(body: Center(child: WeekMark()));
    }
    if (_gate == Gate.offline) return OfflineScreen(onRetry: _session.restore);
    final invite = _invite;
    if (invite != null) {
      return JoinTrainerPage(
        key: ValueKey(invite),
        session: _session,
        token: invite,
        onLogIn: _logIn,
        onHaveCode: _code,
      );
    }
    return switch (_gate) {
      Gate.newcomer => RegisterChoiceScreen(
        onChoice: _choose,
        email: _session.newcomer?.email ?? '',
        onSignOut: _session.signOut,
      ),
      Gate.locked => LockedScreen(
        onHaveCode: _code,
        onSignOut: _session.signOut,
      ),
      Gate.suspended => SuspendedScreen(
        centerName: _session.profile?.memberships.first.centerName ?? '',
        onSignOut: _session.signOut,
      ),
      Gate.shell => widget.shell(context),
      _ => WelcomeScreen(
        session: _session,
        onLogIn: _logIn,
        onCreateAccount: _register,
      ),
    };
  }
}

/// The API did not answer at start. The session is kept.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({required this.onRetry, super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.noConnection,
      lead: l10n.noConnectionLead,
      actions: [PrimaryButton(label: l10n.tryAgain, onPressed: onRetry)],
    );
  }
}
