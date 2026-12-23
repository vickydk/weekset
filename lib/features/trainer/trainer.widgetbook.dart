import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_chip.dart';
import '../auth/auth_api.dart';
import '../auth/session_controller.dart';
import '../auth/token_store.dart';
import '../client/domain/trainer_invite.dart';
import '../client/presentation/join_trainer_view.dart';
import '../schedule/client_week.dart';
import 'domain/clients_page.dart';
import 'presentation/add_client_screen.dart';
import 'presentation/clients_view.dart';
import 'presentation/trainer_register_screen.dart';

WidgetbookFolder trainerFolder() {
  return WidgetbookFolder(
    name: 'PT and clients',
    children: [
      WidgetbookComponent(
        name: 'TrainerRegisterScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (_) => _app(
              TrainerRegisterScreen(
                session: SessionController(
                  api: AuthApi(baseUrl: 'http://example.test'),
                  tokens: MemoryTokenStore(),
                ),
                onBack: () {},
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'ClientsView',
        useCases: [
          WidgetbookUseCase(
            name: 'empty',
            builder: (_) =>
                _clients(const ClientsPage(clients: [], invites: [])),
          ),
          WidgetbookUseCase(
            name: 'clients and invites',
            builder: (_) => _clients(_filled),
          ),
          WidgetbookUseCase(
            name: 'at a center',
            builder: (_) => _clients(const ClientsPage(clients: [])),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'AddClientScreen',
        useCases: [
          WidgetbookUseCase(
            name: 'code',
            builder: (_) => _app(
              AddClientScreen(
                onCreate: (name) async => NewClientInvite(
                  clientName: name,
                  token: '0123456789abcdef0123456789abcdef',
                ),
              ),
            ),
          ),
          WidgetbookUseCase(
            name: 'error',
            builder: (_) => _app(
              AddClientScreen(
                onCreate: (_) async =>
                    throw const AuthException('unexpected error'),
              ),
            ),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'JoinTrainerView',
        useCases: [
          WidgetbookUseCase(name: 'default', builder: (_) => _join()),
          WidgetbookUseCase(
            name: 'error',
            builder: (_) => _join(
              error:
                  'This invite was used, cancelled, or is too old. '
                  'Ask your PT for a new one.',
            ),
          ),
        ],
      ),
    ],
  );
}

const _filled = ClientsPage(
  clients: [
    ClientRow(
      id: 'maya',
      name: 'Maya Chen',
      next: WeekBooking(
        id: '1',
        time: '07:00',
        title: 'Maya Chen',
        status: SessionStatus.confirmed,
        startsAt: '2026-12-25T00:00:00Z',
        endsAt: '2026-12-25T01:00:00Z',
      ),
    ),
    ClientRow(id: 'sam', name: 'Sam Ortiz'),
  ],
  invites: [
    OpenClientInvite(
      id: 'invite',
      clientName: 'Nia',
      expiresAt: '2026-12-30T00:00:00Z',
    ),
  ],
);

Widget _app(Widget home) => MaterialApp(theme: AppTheme.dark(), home: home);

Widget _clients(ClientsPage page) => _app(
  Scaffold(
    body: SafeArea(
      child: ClientsView(
        page: page,
        onAdd: () {},
        onRevoke: (_) {},
        onMovements: () {},
      ),
    ),
  ),
);

Widget _join({String? error}) => _app(
  Scaffold(
    body: SafeArea(
      child: JoinTrainerView(
        invite: const TrainerInvite(
          token: 'token',
          trainerName: 'Alex Tan',
          workplaceName: 'Harbor Club',
        ),
        onJoin: () {},
        onOther: () {},
        error: error,
      ),
    ),
  ),
);
