import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/auth_api.dart';
import '../schedule/domain/booking.dart';
import 'add_client.dart';
import 'client_page.dart';

/// One client in the trainer's list, and their next session.
class ClientSummary {
  const ClientSummary({required this.id, required this.name, this.next});

  final String id;
  final String name;
  final Booking? next;

  factory ClientSummary.fromJson(Map<String, dynamic> json) {
    final next = json['next_session'];
    return ClientSummary(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      next: next is Map<String, dynamic> ? Booking.fromJson(next) : null,
    );
  }
}

/// An invite nobody used yet. The link itself is never listed again.
class OpenInvite {
  const OpenInvite({
    required this.id,
    required this.clientName,
    required this.expiresAt,
  });

  final String id;
  final String clientName;
  final DateTime expiresAt;

  factory OpenInvite.fromJson(Map<String, dynamic> json) => OpenInvite(
    id: json['id'] as String? ?? '',
    clientName: json['client_name'] as String? ?? '',
    expiresAt: instant(json['expires_at']),
  );
}

Future<List<ClientSummary>> loadClients(Backend api) async => [
  for (final row in rowsOf(await api.get('/v1/clients'), 'clients'))
    ClientSummary.fromJson(row),
];

/// Null when a center manages the clients. Then this trainer cannot invite.
Future<List<OpenInvite>?> loadInvites(Backend api) async {
  try {
    return [
      for (final row in rowsOf(await api.get('/v1/client-invites'), 'invites'))
        OpenInvite.fromJson(row),
    ];
  } on AuthException catch (err) {
    if (err.status == 404 || err.status == 403) return null;
    rethrow;
  }
}

class ClientsTab extends StatelessWidget {
  const ClientsTab({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => Loader(
    tab: true,
    listen: desk.changes,
    load: () => (loadClients(desk.api), loadInvites(desk.api)).wait,
    builder: (context, data, reload) => ClientsView(
      clients: data.$1,
      invites: data.$2,
      onRefresh: reload,
      onAdd: () => open<void>(context, AddClientPage(desk: desk)),
      onInvites: () => open<void>(context, InvitesPage(desk: desk)),
      onClient: (client) => open<void>(
        context,
        ClientPage(desk: desk, clientId: client.id, name: client.name),
      ),
    ),
  );
}

class ClientsView extends StatelessWidget {
  const ClientsView({
    required this.clients,
    required this.invites,
    required this.onAdd,
    required this.onInvites,
    required this.onClient,
    this.onRefresh,
    super.key,
  });

  final List<ClientSummary> clients;
  final List<OpenInvite>? invites;
  final VoidCallback onAdd;
  final VoidCallback onInvites;
  final ValueChanged<ClientSummary> onClient;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canInvite = invites != null;
    final waiting = invites?.length ?? 0;
    return PageFrame(
      tab: true,
      eyebrow: l10n.yourClients,
      title: clients.isEmpty ? l10n.noClients : l10n.clients,
      lead: clients.isNotEmpty
          ? l10n.clientsLead
          : canInvite
          ? l10n.noClientsLead
          : l10n.noClientsCenter,
      onRefresh: onRefresh,
      actions: [
        if (canInvite) PrimaryButton(label: l10n.addClient, onPressed: onAdd),
        if (waiting > 0)
          TextLink(label: l10n.waitingCount(waiting), onPressed: onInvites),
      ],
      children: [
        for (final client in clients)
          LinkRow(
            title: client.name,
            sub: client.next == null
                ? l10n.nothingPlanned
                : l10n.nextOn(context.dates.moment(client.next!.startsAt)),
            onTap: () => onClient(client),
          ),
      ],
    );
  }
}
