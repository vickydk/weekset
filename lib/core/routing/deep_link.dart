import '../../features/client/domain/invite_text.dart';

/// A link that opens the app: an invite, or a new password.
sealed class DeepLink {
  const DeepLink();

  /// Reads `weekset://join?token=…`, `https://<host>/j/<token>` and the same
  /// with `reset`. The host is checked by the phone, not here.
  static DeepLink? parse(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) return null;
    final parts = [
      if (uri.scheme == 'weekset' && uri.host.isNotEmpty) uri.host,
      ...uri.pathSegments.where((part) => part.isNotEmpty),
    ];
    if (parts.isEmpty) return null;
    var token = uri.queryParameters['token'] ?? '';
    if (token.isEmpty && parts.length > 1) token = parts[1];
    // A token after # never reaches a server's log.
    if (token.isEmpty) token = uri.fragment.replaceFirst('token=', '');
    if (token.isEmpty) return null;
    switch (parts.first) {
      case 'join' || 'j':
        final invite = trainerInviteIn(token);
        return invite == null ? null : JoinLink(invite);
      case 'reset' || 'r':
        return RegExp(r'^[A-Za-z0-9_-]{16,200}$').hasMatch(token)
            ? ResetLink(token)
            : null;
    }
    return null;
  }
}

class JoinLink extends DeepLink {
  const JoinLink(this.token);
  final String token;
}

class ResetLink extends DeepLink {
  const ResetLink(this.token);
  final String token;
}
