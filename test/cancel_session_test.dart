import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/session_controller.dart';
import 'package:weekset/features/auth/token_store.dart';
import 'package:weekset/features/schedule/client_week_screen.dart';

/// One booking. A cancel is late and counts when [late] is true.
class _Server {
  _Server(this.status, {this.late = false, this.seriesId = ''});

  String status;
  final bool late;
  final String seriesId;
  bool changed = false;
  final posts = <String>[];

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (request.method == 'POST') {
      posts.add(path);
      if (changed) {
        return http.Response(
          '{"error":{"code":"conflict","message":"session cannot be cancelled"}}',
          409,
        );
      }
      status = late ? 'late_cancelled' : 'cancelled';
      return path.endsWith('/skip')
          ? http.Response('', 204)
          : http.Response('{}', 200);
    }
    if (path.endsWith('/cancel-preview')) {
      return http.Response(
        jsonEncode({'late': late, 'counts': late, 'cancel_cutoff_hours': 12}),
        200,
      );
    }
    if (path == '/v1/bookings') {
      return http.Response(
        jsonEncode({
          'bookings': [
            {
              'id': 'b1',
              'series_id': seriesId,
              'status': status,
              'trainer_name': 'Rio',
              'starts_at': '2026-12-25T05:00:00Z',
              'ends_at': '2026-12-25T06:00:00Z',
            },
          ],
        }),
        200,
      );
    }
    return http.Response('{"windows": []}', 200);
  }
}

Future<void> _open(WidgetTester tester, _Server server) async {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = SessionController(
    api: AuthApi(baseUrl: 'http://api.test', client: MockClient(server.handle)),
    tokens: MemoryTokenStore(),
  )..accessToken = 'access';
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      home: Scaffold(body: ClientWeekScreen(session: session)),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a client cancels a request', (tester) async {
    final server = _Server('requested');
    await _open(tester, server);
    await _tap(tester, find.text('Cancel request'));
    expect(find.textContaining('It will not count.'), findsOneWidget);
    await _tap(tester, find.text('Keep it'));
    expect(server.posts, isEmpty);

    await _tap(tester, find.text('Cancel request'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Cancel request'));
    expect(server.posts, ['/v1/bookings/b1/cancel']);
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('No open hours'), findsOneWidget);
    expect(find.text('Cancel request'), findsNothing);
  });

  testWidgets('a late cancel says it counts first', (tester) async {
    final server = _Server('confirmed', late: true);
    await _open(tester, server);
    await _tap(tester, find.text('Cancel session'));
    expect(
      find.text(
        'It starts in less than 12 hours. This session will count.',
      ),
      findsOneWidget,
    );
    expect(server.posts, isEmpty);
    await _tap(tester, find.widgetWithText(FilledButton, 'Cancel session'));
    expect(find.text('Late cancel'), findsOneWidget);
  });

  testWidgets('one date of a fixed week is skipped', (tester) async {
    final server = _Server('confirmed', seriesId: 'week');
    await _open(tester, server);
    await _tap(tester, find.text('Skip this date'));
    expect(find.text('The other weeks stay.'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Cancel session'));
    expect(server.posts, ['/v1/booking-series/week/skip']);
  });

  testWidgets('a session that changed meanwhile is explained', (tester) async {
    final server = _Server('confirmed')..changed = true;
    await _open(tester, server);
    await _tap(tester, find.text('Cancel session'));
    await _tap(tester, find.widgetWithText(FilledButton, 'Cancel session'));
    expect(
      find.text('This session changed. Here is the latest.'),
      findsOneWidget,
    );
  });
}
