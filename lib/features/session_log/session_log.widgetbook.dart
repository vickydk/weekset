import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../core/theme/app_theme.dart';
import '../auth/auth_api.dart';
import '../schedule/session_log.dart';
import 'presentation/session_log_screen.dart';

WidgetbookFolder sessionLogFolder() {
  return WidgetbookFolder(
    name: 'Session log',
    children: [
      WidgetbookComponent(
        name: 'SessionLogScreen',
        useCases: [
          WidgetbookUseCase(name: 'first log', builder: (_) => _log()),
          WidgetbookUseCase(
            name: 'edit',
            builder: (_) => _log(load: () async => _saved),
          ),
          WidgetbookUseCase(
            name: 'did not load',
            builder: (_) => _log(
              load: () async => throw const AuthException('unexpected error'),
            ),
          ),
        ],
      ),
    ],
  );
}

const _saved = SessionLogView(
  note: 'Kept the knee over the toes.',
  updatedAt: '2026-12-21T02:00:00Z',
  exercises: [
    LogExercise(
      name: 'squat',
      sets: [
        LogSet(reps: 10, load: '47.5'),
        LogSet(reps: 10, load: '50'),
      ],
    ),
    LogExercise(
      name: 'seated row',
      sets: [LogSet(reps: 12, load: '30')],
    ),
  ],
);

/// Saving shows the message for a log that was saved somewhere else.
Widget _log({Future<SessionLogView> Function()? load}) {
  return MaterialApp(
    theme: AppTheme.dark(),
    home: SessionLogScreen(
      title: '07:00  Maya Chen',
      onLoad: load,
      onSave: (_, _, _) async =>
          throw const AuthException('log has changed', status: 409),
    ),
  );
}
