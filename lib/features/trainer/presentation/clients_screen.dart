import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/session_controller.dart';
import '../../balance/presentation/balance_screen.dart';
import '../../exercise/exercise_screen.dart';
import '../domain/clients_page.dart';
import 'add_client_screen.dart';
import 'clients_view.dart';

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({required this.session, super.key});

  final SessionController session;

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  ClientsPage? _page;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final page = await widget.session.api.clientsPage(
        accessToken: widget.session.accessToken ?? '',
        centerId: widget.session.centerHeader,
      );
      if (mounted) {
        setState(() {
          _page = page;
          _failed = false;
        });
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _add() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => AddClientScreen(
          onCreate: (name) => widget.session.api.inviteClient(
            accessToken: widget.session.accessToken ?? '',
            clientName: name,
            centerId: widget.session.centerHeader,
          ),
        ),
      ),
    );
    await _load();
  }

  Future<void> _revoke(OpenClientInvite invite) async {
    try {
      await widget.session.api.revokeClientInvite(
        accessToken: widget.session.accessToken ?? '',
        id: invite.id,
        centerId: widget.session.centerHeader,
      );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The invite still works. Try again.')),
        );
      }
    }
    await _load();
  }

  Future<void> _open(ClientRow client) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => BalanceScreen(
          session: widget.session,
          clientId: client.id,
          clientName: client.name,
        ),
      ),
    );
    if (mounted) await _load();
  }

  void _movements() {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.charcoal,
            foregroundColor: AppColors.paper,
            title: const Text('Movements'),
          ),
          body: SafeArea(child: ExerciseScreen(session: widget.session)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    if (page != null) {
      return ClientsView(
        page: page,
        onAdd: _add,
        onRevoke: _revoke,
        onMovements: _movements,
        onOpen: _open,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _failed
          ? Column(
              children: [
                const EmptyState(
                  title: 'Clients did not load',
                  message: 'Check the connection.',
                ),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Try again', onPressed: _load),
              ],
            )
          : const Text(
              'Loading clients',
              style: TextStyle(color: AppColors.muted, fontSize: 14),
            ),
    );
  }
}
