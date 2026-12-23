import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/core/widgets/status_chip.dart';
import 'package:weekset/features/schedule/client_week.dart';
import 'package:weekset/features/schedule/history_page.dart';
import 'package:weekset/features/schedule/history_screen.dart';
import 'package:weekset/features/schedule/session_log.dart';

void main() {
  test('a session log keeps the note, the load, and the edit time', () {
    final log = SessionLogView.fromJson({
      'note': 'felt strong',
      'updated_at': '2026-11-23T08:00:00Z',
      'exercises': [
        {
          'name': 'squat',
          'sets': [
            {'reps': 5, 'load': '40', 'unit': 'kg'},
          ],
        },
      ],
    });
    expect(log.note, 'felt strong');
    expect(log.lines, ['squat  5 × 40 kg']);
    expect(log.updatedAt, '2026-11-23T08:00:00Z');
  });

  test('a comma and a dot are the same load', () {
    expect(parseLoad('47,5'), '47.5');
    expect(parseLoad(' 47.5 '), '47.5');
    expect(parseLoad('0'), '0');
    for (final wrong in ['', 'abc', '-5', '1000', '47.555', '4 7']) {
      expect(parseLoad(wrong), isNull, reason: wrong);
    }
  });

  testWidgets('history pages back and opens one session', (tester) async {
    final asked = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: HistoryList(
            onPage: (before) async {
              asked.add(before);
              return before.isEmpty
                  ? HistoryPage(
                      bookings: [_done('new', '2026-12-21T00:00:00Z')],
                      nextBefore: '2026-12-21T00:00:00Z',
                    )
                  : HistoryPage(
                      bookings: [_done('old', '2026-10-05T00:00:00Z')],
                      nextBefore: '',
                    );
            },
            onRead: (booking) async => SessionLogView(
              note: 'note ${booking.id}',
              updatedAt: '2026-12-21T02:00:00Z',
              exercises: const [
                LogExercise(
                  name: 'squat',
                  sets: [LogSet(reps: 5, load: '40')],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Older sessions'));
    await tester.pumpAndSettle();
    expect(asked, ['', '2026-12-21T00:00:00Z']);
    expect(find.byType(ListTile), findsNWidgets(2));
    expect(find.text('Older sessions'), findsNothing);

    await tester.tap(find.byType(ListTile).last);
    await tester.pumpAndSettle();
    expect(find.text('note old'), findsOneWidget);
    expect(find.text('squat  5 × 40 kg'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}

WeekBooking _done(String id, String startsAt) {
  return WeekBooking(
    id: id,
    time: '07:00',
    title: 'Alex',
    status: SessionStatus.completed,
    startsAt: startsAt,
    endsAt: startsAt,
  );
}
