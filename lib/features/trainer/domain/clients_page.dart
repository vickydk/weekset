import '../../schedule/client_week.dart';

/// One client and the next session, when one is planned.
class ClientRow {
  const ClientRow({required this.id, required this.name, this.next});

  final String id;
  final String name;
  final WeekBooking? next;

  factory ClientRow.fromJson(Map<String, dynamic> json) {
    final next = json['next_session'];
    return ClientRow(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      next: next is Map<String, dynamic> ? WeekBooking.fromJson(next) : null,
    );
  }
}

/// An invite nobody used yet. The code itself is never listed again.
class OpenClientInvite {
  const OpenClientInvite({
    required this.id,
    required this.clientName,
    required this.expiresAt,
  });

  final String id;
  final String clientName;
  final String expiresAt;

  factory OpenClientInvite.fromJson(Map<String, dynamic> json) {
    return OpenClientInvite(
      id: json['id'] as String? ?? '',
      clientName: json['client_name'] as String? ?? '',
      expiresAt: json['expires_at'] as String? ?? '',
    );
  }
}

/// A new invite. The API returns the code and the link only once.
class NewClientInvite {
  const NewClientInvite({
    required this.clientName,
    required this.token,
    this.link = '',
  });

  final String clientName;
  final String token;

  /// Empty until the API has an address for invite links.
  final String link;

  factory NewClientInvite.fromJson(Map<String, dynamic> json) {
    return NewClientInvite(
      clientName: json['client_name'] as String? ?? '',
      token: json['token'] as String? ?? '',
      link: json['link'] as String? ?? '',
    );
  }

  /// What the PT sends. The client can paste the whole message.
  String get message => link.isEmpty
      ? 'Join me on Weekset. Create a client account, tap "I have a code", '
            'and paste this message.\n\n$token'
      : 'Join me on Weekset: $link';
}

/// The Clients tab.
class ClientsPage {
  const ClientsPage({required this.clients, this.invites});

  final List<ClientRow> clients;

  /// Null when a center manages the clients, so this PT cannot invite.
  final List<OpenClientInvite>? invites;

  bool get canInvite => invites != null;
}
