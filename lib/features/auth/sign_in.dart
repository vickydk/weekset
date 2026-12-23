/// The person behind the sign-in. They may have no Weekset account yet.
class SignedInPerson {
  const SignedInPerson({
    required this.id,
    this.email = '',
    this.name = '',
    this.hasPassword = false,
  });

  final String id;
  final String email;

  /// What Google or Apple says. Often empty.
  final String name;

  /// False for somebody who uses only Google or Apple.
  final bool hasPassword;
}

/// Who somebody is. What they may open comes from the API.
///
/// Every method throws an `AuthException`: without a status when there is no
/// signal, and otherwise with a code the app has words for.
abstract class SignIn {
  /// Google and Apple show only in a build that is set up for them.
  bool get hasGoogle;
  bool get hasApple;

  SignedInPerson? get current;

  /// Waits until the phone knows who was signed in before.
  Future<SignedInPerson?> restore();

  /// False when the person closed the window.
  Future<bool> google();
  Future<bool> apple();

  Future<void> email(String email, String password);
  Future<void> register(String email, String password);
  Future<void> changePassword(String current, String next);

  /// The answer is the same for an unknown email. [language] is `en` or `id`.
  Future<void> sendReset(String email, String language);

  Future<void> signOut();

  /// Goes with every request. Null when nobody is signed in any more. [fresh]
  /// asks for a new one, after the API refused the last.
  Future<String?> token({bool fresh = false});
}
