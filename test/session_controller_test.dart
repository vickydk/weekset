import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/session_controller.dart';
import 'package:weekset/features/auth/sign_in.dart';
import 'package:weekset/widgetbook/sample_sign_in.dart';

final _me = {
  'id': 'user',
  'email': 'alex@harbor.club',
  'display_name': 'Alex',
  'account_type': 'trainer',
  'memberships': [
    {
      'role': 'trainer',
      'status': 'active',
      'fitness_center_id': 'harbor',
      'center_name': 'Harbor',
    },
  ],
};

/// An API that accepts tokens from [oldest] on.
class _Server {
  int oldest = 1;
  bool down = false;
  bool unsure = false;
  bool known = true;
  final calls = <String>[];

  Future<http.Response> handle(http.Request request) async {
    if (down) throw http.ClientException('no connection');
    calls.add(request.url.path);
    if (unsure) {
      return http.Response(
        '{"error": {"code": "sign_in_unavailable", "message": "later"}}',
        503,
      );
    }
    final sent = request.headers['Authorization'] ?? '';
    final number = int.tryParse(sent.replaceFirst('Bearer token-', ''));
    if (number == null || number < oldest) return http.Response('{}', 401);
    switch (request.url.path) {
      case '/v1/auth/login' when !known:
        return http.Response(
          '{"error": {"code": "no_account", "message": "new"}}',
          404,
        );
      case '/v1/auth/signup' when known:
        return http.Response(
          '{"error": {"code": "already_registered", "message": "twice"}}',
          409,
        );
      case '/v1/auth/signup':
        known = true;
        return http.Response(jsonEncode(_me), 201);
      case '/v1/auth/login' || '/v1/me':
        return http.Response(jsonEncode(_me), 200);
    }
    return http.Response('{"notifications": []}', 200);
  }
}

void main() {
  late _Server server;
  late SampleSignIn signIn;
  late SessionController session;

  setUp(() {
    server = _Server();
    signIn = SampleSignIn(
      current: const SignedInPerson(id: 'alex', email: 'alex@harbor.club'),
    );
    session = SessionController(
      api: AuthApi(
        client: MockClient(server.handle),
        baseUrl: 'http://api.test',
      ),
      signIn: signIn,
    );
  });

  test('opening the app again keeps the person signed in', () async {
    await session.restore();
    expect(session.gate, Gate.shell);
    expect(signIn.tokens, 1);
  });

  test('nobody signed in goes to welcome without asking the API', () async {
    signIn.current = null;
    await session.restore();
    expect(session.gate, Gate.welcome);
    expect(server.calls, isEmpty);
  });

  test('a refused token is renewed once and the call goes on', () async {
    await session.restore();
    server.oldest = 2;
    final json = await session.api.call('GET', '/v1/notifications');
    expect(json['notifications'], isEmpty);
    expect(signIn.tokens, 2);
  });

  test('an ended session goes to welcome', () async {
    await session.restore();
    signIn.ended = true;
    var alertsStopped = 0;
    session.onForgotten = () async => alertsStopped++;
    await expectLater(
      session.api.call('GET', '/v1/notifications'),
      throwsA(isA<AuthException>().having((e) => e.status, 'status', 401)),
    );
    expect(session.gate, Gate.welcome);
    expect(signIn.current, isNull);
    expect(alertsStopped, 1);
  });

  test('an account that is gone goes to welcome', () async {
    server.oldest = 99;
    await session.restore();
    expect(session.gate, Gate.welcome);
    expect(signIn.current, isNull);
  });

  for (final (name, change) in <(String, void Function(bool))>[
    ('no connection', (on) => server.down = on),
    ('an API that cannot check the token', (on) => server.unsure = on),
  ]) {
    test('$name does not sign the person out', () async {
      change(true);
      await session.restore();
      expect(session.gate, Gate.offline);
      expect(signIn.current, isNotNull);
      change(false);
      await session.restore();
      expect(session.gate, Gate.shell);
    });
  }

  test('a person without an account chooses a role', () async {
    server.known = false;
    await session.restore();
    expect(session.gate, Gate.newcomer);
    expect(session.newcomer?.email, 'alex@harbor.club');
    await session.register(displayName: 'Alex', accountType: 'trainer');
    expect(session.gate, Gate.shell);
    expect(session.newcomer, isNull);
  });

  test('an account whose answer was lost is opened', () async {
    await session.register(displayName: 'Alex', accountType: 'trainer');
    expect(session.gate, Gate.shell);
    expect(server.calls, ['/v1/auth/signup', '/v1/auth/login']);
  });

  test('an email that signs in already is not taken over', () async {
    signIn
      ..current = null
      ..passwords['maya@harbor.club'] = 'her-password';
    await expectLater(
      session.register(
        displayName: 'Maya',
        accountType: 'client',
        account: (email: 'maya@harbor.club', password: 'a-guess'),
      ),
      throwsA(isA<AuthException>().having((e) => e.code, 'code', 'email_in_use')),
    );
    expect(server.calls, isEmpty);
  });
}
