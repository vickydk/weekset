import '../features/auth/auth_api.dart';
import '../features/auth/sign_in.dart';

/// Signs in without a network, for sample pages and tests. It knows the
/// accounts in [passwords].
class SampleSignIn implements SignIn {
  SampleSignIn({
    this.current,
    this.hasGoogle = false,
    this.hasApple = false,
    this.googlePerson,
    Map<String, String>? passwords,
  }) : passwords = passwords ?? {};

  @override
  SignedInPerson? current;
  @override
  final bool hasGoogle;
  @override
  final bool hasApple;

  /// Who comes back from Google. Null closes the window.
  SignedInPerson? googlePerson;
  final Map<String, String> passwords;

  /// The number in the token. A fresh one counts up.
  int tokens = 1;
  bool ended = false;
  final resets = <String>[];

  @override
  Future<SignedInPerson?> restore() async => current;

  @override
  Future<bool> google() async {
    if (googlePerson == null) return false;
    current = googlePerson;
    return true;
  }

  @override
  Future<bool> apple() => google();

  @override
  Future<void> email(String email, String password) async {
    final known = email.toLowerCase();
    if (passwords[known] != password) throw _wrong;
    current = SignedInPerson(id: known, email: known, hasPassword: true);
  }

  @override
  Future<void> register(String email, String password) async {
    final wanted = email.toLowerCase();
    if (passwords.containsKey(wanted)) {
      throw const AuthException('in use', status: 409, code: 'email_in_use');
    }
    passwords[wanted] = password;
    await this.email(wanted, password);
  }

  @override
  Future<void> changePassword(String current, String next) async {
    final email = this.current?.email ?? '';
    if (passwords[email] != current) throw _wrong;
    passwords[email] = next;
  }

  @override
  Future<void> sendReset(String email, String language) async =>
      resets.add('$email $language');

  @override
  Future<void> signOut() async => current = null;

  @override
  Future<String?> token({bool fresh = false}) async {
    if (current == null || ended) return null;
    if (fresh) tokens++;
    return 'token-$tokens';
  }

  static const _wrong = AuthException(
    'wrong',
    status: 400,
    code: 'wrong_password',
  );
}
