import 'package:flutter/material.dart';

import '../../../core/format/dates.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../domain/clients_page.dart';

/// The PT's clients, then the invites nobody used yet.
class ClientsView extends StatelessWidget {
  const ClientsView({
    required this.page,
    required this.onAdd,
    required this.onRevoke,
    required this.onMovements,
    this.onOpen,
    super.key,
  });

  final ClientsPage page;
  final VoidCallback onAdd;
  final ValueChanged<OpenClientInvite> onRevoke;
  final VoidCallback onMovements;

  /// Opens one client's sessions.
  final ValueChanged<ClientRow>? onOpen;

  @override
  Widget build(BuildContext context) {
    final invites = page.invites ?? const <OpenClientInvite>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        if (page.clients.isEmpty)
          EmptyState(
            title: 'No clients yet',
            message: page.canInvite
                ? 'Add a client and send them the invite.'
                : 'Your center assigns clients to you.',
          ),
        for (final client in page.clients)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              client.name,
              style: const TextStyle(color: AppColors.paper, fontSize: 18),
            ),
            subtitle: Text(
              _next(client),
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
            trailing: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sessions',
                  style: TextStyle(color: AppColors.muted, fontSize: 14),
                ),
                Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
            onTap: onOpen == null ? null : () => onOpen!(client),
          ),
        if (invites.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Waiting to join',
            style: TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          for (final invite in invites)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                invite.clientName,
                style: const TextStyle(color: AppColors.paper, fontSize: 16),
              ),
              subtitle: Text(
                'Works until ${dayLabelOf(invite.expiresAt)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 14),
              ),
              trailing: TextButton(
                onPressed: () => onRevoke(invite),
                style: TextButton.styleFrom(foregroundColor: AppColors.clay),
                child: const Text('Cancel'),
              ),
            ),
        ],
        const SizedBox(height: 16),
        if (page.canInvite)
          PrimaryButton(label: 'Add client', onPressed: onAdd),
        SecondaryButton(label: 'Movements', onPressed: onMovements),
      ],
    );
  }

  String _next(ClientRow client) {
    final next = client.next;
    return next == null
        ? 'No session planned'
        : 'Next: ${next.day}, ${next.time}';
  }
}
