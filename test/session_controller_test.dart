import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/session_controller.dart';
import 'package:weekset/features/auth/token_store.dart';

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

/// An API that accepts one access token and one refresh token at a time.
class _Server {
  String access = 'access-1';
  String refresh = 'refresh-1';
  int renewals = 0;
  bool down = false;

  Future<http.Response> handle(http.Request request) async {
    if (down) throw http.ClientException('no connection');
    if (request.url.path == '/v1/auth/refresh') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['refresh_token'] != refresh) return http.Response('{}', 401);
      renewals++;
      access = 'access-${renewals + 1}';
      refresh = 'refresh-${renewals + 1}';
      return http.Response(
        jsonEncode({..._me, 'access_token': access, 'refresh_token': refresh}),
        200,
      );
    }
    if (request.headers['Authorization'] != 'Bearer $access') {
      return http.Response('{}', 401);
    }
    if (request.url.path == '/v1/me') {
      return http.Response(jsonEncode(_me), 200);
    }
    return http.Response('{"notifications": []}', 200);
  }
}

void main() {
  late _Server server;
  late MemoryTokenStore tokens;
  late SessionController session;

  setUp(() {
    server = _Server();
    tokens = MemoryTokenStore()
      ..current = const StoredTokens(access: 'access-1', refresh: 'refresh-1');
    session = SessionController(
      api: AuthApi(
        client: MockClient(server.handle),
        baseUrl: 'http://api.test',
      ),
      tokens: tokens,
    );
  });

  test('opening the app again keeps the access token', () async {
    await session.restore();
    expect(session.gate, Gate.shell);
    expect(session.accessToken, 'access-1');
  });

  test('opening the app after the token expired renews it', () async {
    server.access = 'expired';
    await session.restore();
    expect(session.gate, Gate.shell);
    expect(session.accessToken, 'access-2');
    expect(tokens.current!.refresh, 'refresh-2');
  });

  test('opening the app after the session ended goes to welcome', () async {
    server
      ..access = 'expired'
      ..refresh = 'revoked';
    await session.restore();
    expect(session.gate, Gate.welcome);
    expect(tokens.current, isNull);
  });

  test('requests that expire together renew the session once', () async {
    await session.restore();
    server.access = 'expired';
    final old = session.accessToken!;
    await Future.wait([
      for (var i = 0; i < 3; i++)
        session.api.call('GET', '/v1/notifications', accessToken: old),
    ]);
    expect(server.renewals, 1);
    expect(session.accessToken, 'access-2');
    await session.api.call('GET', '/v1/notifications', accessToken: old);
    expect(server.renewals, 1);
  });

  test('no connection at start does not sign the person out', () async {
    server.down = true;
    await session.restore();
    expect(session.gate, Gate.offline);
    expect(tokens.current, isNotNull);
    server.down = false;
    await session.restore();
    expect(session.gate, Gate.shell);
  });
}
