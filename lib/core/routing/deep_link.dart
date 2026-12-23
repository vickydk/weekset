import '../../features/client/domain/invite_text.dart';

/// A link that opens the app. An invite is the only kind now.
sealed class DeepLink {
  const DeepLink();

  /// Reads `weekset://join?token=…` and `https://<host>/j/<token>`. The host is
  /// checked by the phone, not here.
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
    }
    return null;
  }
}

class JoinLink extends DeepLink {
  const JoinLink(this.token);
  final String token;
}
