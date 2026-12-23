import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/auth/session_controller.dart';
import 'package:weekset/features/auth/token_store.dart';
import 'package:weekset/features/schedule/add_hours_dialog.dart';
import 'package:weekset/features/schedule/availability_screen.dart';

void main() {
  test('a clock is read as hours and minutes', () {
    expect(parseClock('7:00'), '07:00');
    expect(parseClock(' 19.30 '), '19:30');
    for (final wrong in ['', '7', '24:00', '07:60', 'seven']) {
      expect(parseClock(wrong), isNull, reason: wrong);
    }
  });

  testWidgets('hours are added while the dialog closes', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var template = <Object?>[
      {'weekday': 1, 'local_start': '09:00', 'local_end': '10:00'},
    ];
    final session = SessionController(
      api: AuthApi(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          if (request.method == 'PUT') {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            template = body['windows'] as List<Object?>;
            return http.Response('', 204);
          }
          return http.Response(
            jsonEncode({
              'bookings': <Object>[],
              'windows': <Object>[],
              'closed': <Object>[],
              'template': template,
            }),
            200,
          );
        }),
      ),
      tokens: MemoryTokenStore(),
    )..accessToken = 'access';
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: AvailabilityScreen(session: session)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add hours'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '09:30');
    await tester.enterText(fields.at(1), '10:30');
    await tester.tap(find.text('Save hours'));
    await tester.pumpAndSettle();
    expect(find.text('You already have hours at that time.'), findsOneWidget);

    await tester.enterText(fields.at(0), '7:00');
    await tester.enterText(fields.at(1), '8:00');
    await tester.tap(find.text('Save hours'));
    // Every frame of the closing animation, with the keyboard still open.
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AddHoursDialog), findsNothing);
    expect(template, [
      {'weekday': 1, 'local_start': '09:00', 'local_end': '10:00'},
      {'weekday': 1, 'local_start': '07:00', 'local_end': '08:00'},
    ]);
  });
}
