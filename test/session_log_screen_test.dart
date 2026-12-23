import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/schedule/session_log.dart';
import 'package:weekset/features/session_log/presentation/session_log_screen.dart';

const _saved = SessionLogView(
  note: 'felt strong',
  updatedAt: '2026-12-21T02:00:00.123456Z',
  exercises: [
    LogExercise(
      name: 'squat',
      sets: [
        LogSet(reps: 5, load: '40'),
        LogSet(reps: 5, load: '42.5'),
      ],
    ),
    LogExercise(
      name: 'row',
      sets: [LogSet(reps: 12, load: '30')],
    ),
  ],
);

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(theme: AppTheme.dark(), home: child));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('an edit starts from the saved log and names its version', (
    tester,
  ) async {
    String? sentNote;
    String? sentVersion;
    var sent = <LogExercise>[];
    await _pump(
      tester,
      SessionLogScreen(
        title: '07:00  Maya',
        onLoad: () async => _saved,
        onSave: (note, exercises, seen) async {
          sentNote = note;
          sentVersion = seen;
          sent = exercises;
        },
      ),
    );
    expect(find.text('row'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '42.5'), '45,5');
    await tester.tap(find.text('Save log'));
    await tester.pumpAndSettle();

    expect(sentNote, 'felt strong');
    expect(sentVersion, _saved.updatedAt);
    expect(sent.length, 2);
    expect(sent.first.sets.last.load, '45.5');
  });

  testWidgets('a log that does not load cannot be replaced', (tester) async {
    await _pump(
      tester,
      SessionLogScreen(
        title: '07:00  Maya',
        onLoad: () async => throw const AuthException('unexpected error'),
        onSave: (_, _, _) async => fail('nothing to save'),
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Save log'), findsNothing);
  });

  testWidgets('a wrong load stops the save and keeps the text', (tester) async {
    var saves = 0;
    await _pump(
      tester,
      SessionLogScreen(
        title: '07:00  Maya',
        onSave: (_, _, _) async {
          saves++;
        },
      ),
    );
    await tester.enterText(find.byType(TextField).at(0), 'squat');
    await tester.enterText(find.byType(TextField).at(1), '5');
    await tester.enterText(find.byType(TextField).at(2), 'heavy');
    await tester.tap(find.text('Save log'));
    await tester.pumpAndSettle();
    expect(
      find.text('Check the reps and load of squat, set 1.'),
      findsOneWidget,
    );
    expect(find.text('heavy'), findsOneWidget);
    expect(saves, 0);
  });

  testWidgets('a newer log is not replaced', (tester) async {
    await _pump(
      tester,
      SessionLogScreen(
        title: '07:00  Maya',
        onLoad: () async => _saved,
        onSave: (_, _, _) async =>
            throw const AuthException('log has changed', status: 409),
      ),
    );
    await tester.tap(find.text('Save log'));
    await tester.pumpAndSettle();
    expect(find.text('Load the saved log'), findsOneWidget);
  });
}
