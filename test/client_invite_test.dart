import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/app.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/core/widgets/locked_screen.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/register_screen.dart';
import 'package:weekset/features/auth/token_store.dart';
import 'package:weekset/features/client/domain/invite_text.dart';
import 'package:weekset/features/shell/role_shell.dart';
import 'package:weekset/features/trainer/domain/clients_page.dart';
import 'package:weekset/features/trainer/domain/timezone_guess.dart';
import 'package:weekset/features/trainer/presentation/add_client_screen.dart';
import 'package:weekset/features/trainer/presentation/clients_view.dart';

const _token = '0123456789abcdef0123456789abcdef';

/// A small API. A client has no membership until they accept [_token].
class _Server {
  String type = '';
  bool member = false;
  bool used = false;
  Map<String, dynamic> workspace = {};

  Map<String, dynamic> get _me => {
    'id': 'user',
    'email': 'user@harbor.club',
    'display_name': 'User',
    'account_type': type,
    'memberships': [
      if (member)
        {
          'role': type,
          'status': 'active',
          'fitness_center_id': 'gym',
          'center_name': 'Anytime',
        },
    ],
  };

  Future<http.Response> handle(http.Request request) async {
    http.Response json(int status, Object body) =>
        http.Response(jsonEncode(body), status);
    final session = {'access_token': 'access', 'refresh_token': 'refresh'};
    switch ('${request.method} ${request.url.path}') {
      case 'POST /v1/trainer-workspaces':
        workspace = jsonDecode(request.body) as Map<String, dynamic>;
        type = 'trainer';
        member = true;
        return json(201, {..._me, ...session});
      case 'POST /v1/auth/register':
        type = 'client';
        return json(201, {..._me, ...session});
      case 'GET /v1/client-invites/preview':
        if (used || request.url.queryParameters['token'] != _token) {
          return json(400, {
            'error': {
              'code': 'validation_error',
              'message': 'invite is not valid',
            },
          });
        }
        return json(200, {'trainer_name': 'Rio', 'workplace_name': 'Anytime'});
      case 'POST /v1/client-invites/accept':
        member = true;
        return http.Response('', 204);
      case 'GET /v1/me':
        return json(200, _me);
      case 'GET /v1/home':
        return json(200, {'question': 'Home is open'});
    }
    return json(404, {
      'error': {'code': 'not_found', 'message': 'not found'},
    });
  }
}

Future<void> _phone(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(child);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, _Server server) => _phone(
  tester,
  WeeksetApp(
    api: AuthApi(client: MockClient(server.handle), baseUrl: 'http://api.test'),
    tokens: MemoryTokenStore(),
  ),
);

Finder _field(String hint) => find.widgetWithText(TextField, hint);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _registerClient(WidgetTester tester) async {
  await _tap(tester, find.text('Create account'));
  await _tap(tester, find.text('Client'));
  await tester.enterText(_field('Maya Chen'), 'Nia');
  await tester.enterText(_field('maya@harbor.club'), 'nia@harbor.club');
  await tester.enterText(_field('At least 8 characters'), 'long-enough');
  await _tap(tester, find.text('Create account').last);
  await _tap(tester, find.text('I have a code'));
}

void main() {
  test('the code is found inside a link or a whole message', () {
    expect(trainerInviteIn(_token), _token);
    expect(
      trainerInviteIn('https://example.test/join?token=$_token'),
      _token,
    );
    const invite = NewClientInvite(clientName: 'Nia', token: _token);
    expect(trainerInviteIn(invite.message), _token);
    expect(trainerInviteIn('0123456789abcdef'), isNull);
    expect(trainerInviteIn('a$_token'), isNull);
    expect(trainerInviteIn(''), isNull);
  });

  test('Indonesia has three timezones', () {
    expect(timezoneFor(const Duration(hours: 7)), 'Asia/Jakarta');
    expect(timezoneFor(const Duration(hours: 8)), 'Asia/Makassar');
    expect(timezoneFor(const Duration(hours: 9)), 'Asia/Jayapura');
    expect(timezoneFor(const Duration(hours: 1)), '');
  });

  testWidgets('a PT registers alone and lands on Today', (tester) async {
    final server = _Server();
    await _open(tester, server);
    await _tap(tester, find.text('Create account'));
    await _tap(tester, find.text('PT'));
    final fields = find.byType(TextField);
    final typed = [
      'Rio',
      'Anytime',
      'rio@harbor.club',
      'short',
      'Asia/Jakarta',
    ];
    for (final (index, text) in typed.indexed) {
      await tester.enterText(fields.at(index), text);
    }
    await _tap(tester, find.text('Create account'));
    expect(
      find.text('The password needs at least 8 characters.'),
      findsOneWidget,
    );
    expect(server.workspace, isEmpty);

    await tester.enterText(fields.at(3), 'long-enough');
    await _tap(tester, find.text('Create account'));
    expect(find.byType(RoleShell), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
    expect(server.workspace['workplace_name'], 'Anytime');
    expect(server.workspace['timezone'], 'Asia/Jakarta');
  });

  testWidgets('a client sees the PT before joining', (tester) async {
    final server = _Server();
    await _open(tester, server);
    await _registerClient(tester);
    await tester.enterText(
      _field('Paste the code'),
      const NewClientInvite(clientName: 'Nia', token: _token).message,
    );
    await _tap(tester, find.text('Join'));
    expect(find.text('Join Rio'), findsOneWidget);
    expect(find.text('Anytime'), findsOneWidget);
    expect(server.member, isFalse);

    await _tap(tester, find.text('Join'));
    expect(find.byType(RoleShell), findsOneWidget);
  });

  testWidgets('a used invite says so and joins nobody', (tester) async {
    final server = _Server()..used = true;
    await _open(tester, server);
    await _registerClient(tester);
    await tester.enterText(_field('Paste the code'), _token);
    await _tap(tester, find.text('Join'));
    expect(find.textContaining('This invite was used'), findsOneWidget);
    expect(server.member, isFalse);
    await _tap(tester, find.text('Back'));
    expect(find.byType(LockedScreen), findsOneWidget);
  });

  testWidgets('center roles stay hidden unless the build shows them', (
    tester,
  ) async {
    Widget choices(bool centerRoles) => MaterialApp(
      theme: AppTheme.dark(),
      home: RegisterChoiceScreen(
        onChoice: (_) {},
        onBack: () {},
        centerRoles: centerRoles,
      ),
    );
    await _phone(tester, choices(false));
    expect(find.text('Manager'), findsNothing);
    expect(find.text('Fitness center'), findsNothing);
    await _phone(tester, choices(true));
    expect(find.text('Manager'), findsOneWidget);
    expect(find.text('PT at a center'), findsOneWidget);
  });

  testWidgets('an invite is copied as a message to send', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _phone(
      tester,
      MaterialApp(
        theme: AppTheme.dark(),
        home: AddClientScreen(
          onCreate: (name) async =>
              NewClientInvite(clientName: name, token: _token),
        ),
      ),
    );
    await _tap(tester, find.text('Create invite'));
    expect(find.text("Enter the client's name."), findsOneWidget);
    await tester.enterText(_field('Maya Chen'), 'Nia');
    await _tap(tester, find.text('Create invite'));
    await _tap(tester, find.text('Copy message'));
    expect(copied, contains(_token));
    expect(find.text('Copied'), findsOneWidget);
  });

  testWidgets('a PT at a center cannot invite', (tester) async {
    await _phone(
      tester,
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: ClientsView(
            page: const ClientsPage(
              clients: [ClientRow(id: 'maya', name: 'Maya Chen')],
            ),
            onAdd: () {},
            onRevoke: (_) {},
            onMovements: () {},
          ),
        ),
      ),
    );
    expect(find.text('Maya Chen'), findsOneWidget);
    expect(find.text('No session planned'), findsOneWidget);
    expect(find.text('Add client'), findsNothing);
  });
}
