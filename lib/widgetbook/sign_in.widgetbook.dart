import '../core/widgets/locked_screen.dart';
import '../core/widgets/suspended_screen.dart';
import '../features/auth/auth_api.dart';
import '../features/client/domain/trainer_invite.dart';
import '../features/auth/auth_gate.dart';
import '../features/auth/join_screens.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/reset_screen.dart';
import '../features/auth/session_controller.dart';
import '../features/auth/token_store.dart';
import '../features/auth/welcome_screen.dart';
import '../features/center/center_register_screen.dart';
import '../features/trainer/presentation/trainer_register_screen.dart';
import '../core/storage/local_store.dart';
import 'sample_club.dart';

class _Api extends AuthApi {
  _Api({this.valid = true}) : super(baseUrl: 'http://api.invalid');

  final bool valid;

  @override
  Future<TrainerInvite> previewTrainerInvite(String token) async => valid
      ? const TrainerInvite(
          trainerName: 'Alex Rivera',
          workplaceName: 'Harbor Club',
          token: 'sample',
        )
      : throw const AuthException('used', status: 400, code: 'invite_used');
}

SessionController _session({bool valid = true}) => SessionController(
  api: _Api(valid: valid),
  tokens: MemoryTokenStore(),
  store: MemoryLocalStore(),
);

/// Every page before a person is signed in.
final List<SamplePage> signInPages = [
  ('Welcome', () => WelcomeScreen(onLogIn: () {}, onCreateAccount: () {})),
  ('Log in', () => LoginScreen(session: _session(), onForgot: () {})),
  ('Create account', () => RegisterChoiceScreen(onChoice: (_) {})),
  (
    'Create account, center roles',
    () => RegisterChoiceScreen(onChoice: (_) {}, centerRoles: true),
  ),
  (
    'Your account',
    () => RegisterAccountScreen(
      choice: AccountChoice.trainer,
      session: _session(),
    ),
  ),
  (
    'Trainer starts alone',
    () => TrainerRegisterScreen(
      session: _session(),
      onLogIn: () {},
      offset: const Duration(hours: 7),
    ),
  ),
  ('Open a center', () => CenterRegisterScreen(session: _session())),
  (
    'Join a trainer',
    () => JoinTrainerPage(
      session: _session(),
      token: 'sample',
      onLogIn: () {},
      onHaveCode: () {},
    ),
  ),
  (
    'Join a trainer, used',
    () => JoinTrainerPage(
      session: _session(valid: false),
      token: 'sample',
      onLogIn: () {},
      onHaveCode: () {},
    ),
  ),
  ('Join with a code', () => CodeScreen(session: _session())),
  ('Reset password', () => ResetPasswordScreen(api: _Api())),
  (
    'New password',
    () => NewPasswordScreen(api: _Api(), token: 'sample', onDone: () {}),
  ),
  ('Account ready', () => LockedScreen(onHaveCode: () {}, onSignOut: () {})),
  (
    'Membership paused',
    () => SuspendedScreen(centerName: 'Harbor Club', onSignOut: () {}),
  ),
  ('No connection', () => OfflineScreen(onRetry: () {})),
];
