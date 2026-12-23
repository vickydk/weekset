import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/format/dates.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/core/widgets/status_chip.dart';
import 'package:weekset/features/home/home_card.dart';

void main() {
  test('dates read the way the person says them', () {
    expect(dayLabel(DateTime(2026, 12, 25)), 'Fri 25 Dec');
    expect(dayLabelOf(''), '');
    expect(localDate(DateTime(2026, 1, 5, 6)), '2026-01-05');
  });

  test('a status from a newer API does not break the app', () {
    expect(SessionStatus.fromApi('no_show'), SessionStatus.noShow);
    expect(SessionStatus.fromApi('something_new'), SessionStatus.unknown);
  });

  testWidgets('a fixed week is one decision on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final card = HomeCard.fromJson({
      'question': 'Who needs me today?',
      'requests': [
        {
          'id': 'b1',
          'series_id': 'week',
          'client_name': 'Maya',
          'dates': [
            {'day': '2026-12-25', 'time': '06:00'},
            {'day': '2027-01-01', 'time': '06:00'},
          ],
        },
      ],
      'sessions': [
        {
          'id': 'b0',
          'time': '06:00',
          'client_name': 'Maya',
          'status': 'requested',
        },
        {
          'id': 'x1',
          'time': '06:30',
          'client_name': 'Nia',
          'status': 'cancelled',
        },
        {
          'id': 'c1',
          'time': '07:00',
          'client_name': 'Sam',
          'status': 'confirmed',
        },
        {
          'id': 'd1',
          'time': '08:00',
          'client_name': 'Rio',
          'status': 'completed',
          'has_log': true,
        },
      ],
    });
    final decided = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: HomeDashboard(
            card: card,
            onPrimary: () {},
            onDecide: (request, action) =>
                decided.add('$action ${request.seriesId}'),
            onLog: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('2 dates, Fri 25 Dec to Fri 1 Jan'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    final heading = tester.getTopLeft(find.text('Waiting for your answer')).dy;
    expect(tester.getTopLeft(find.text('Sam')).dy, lessThan(heading));
    expect(tester.getTopLeft(find.text('Maya')).dy, greaterThan(heading));
    expect(find.text('Nia'), findsNothing);
    expect(find.text('Write the log'), findsOneWidget);
    expect(find.text('Edit the log'), findsOneWidget);
    await tester.tap(find.text('Confirm all'));
    expect(decided, ['confirm week']);
  });

  testWidgets('a request for another day does not fill today', (tester) async {
    final card = HomeCard.fromJson({
      'question': 'Who needs me today?',
      'empty_title': 'No one booked.',
      'requests': [
        {
          'id': 'b1',
          'client_name': 'Maya',
          'dates': [
            {'day': '2026-12-28', 'time': '07:00'},
          ],
        },
      ],
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: HomeDashboard(
            card: card,
            onPrimary: () {},
            onDecide: (_, _) {},
          ),
        ),
      ),
    );
    expect(find.text('No one booked.'), findsOneWidget);
    expect(find.text('Waiting for your answer'), findsOneWidget);
    expect(find.text('Mon 28 Dec'), findsOneWidget);
    expect(find.text('Confirm'), findsOneWidget);
  });
}
