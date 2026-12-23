import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import 'progress.dart';

/// The client's own path, or one client of a trainer.
String progressPath(String? clientId) =>
    clientId == null ? '/v1/progress' : '/v1/clients/$clientId/progress';

Future<List<ExerciseProgress>> loadProgress(
  Backend api,
  String? clientId,
) async => [
  for (final row in rowsOf(await api.get(progressPath(clientId)), 'exercises'))
    ExerciseProgress.fromJson(row),
];

/// The last and best load of every exercise.
class ExerciseList extends StatelessWidget {
  const ExerciseList({
    required this.exercises,
    required this.onOpen,
    super.key,
  });

  final List<ExerciseProgress> exercises;
  final ValueChanged<ExerciseProgress> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    if (exercises.isEmpty) return Text(l10n.noExercises, style: rowQuiet);
    return Column(
      children: [
        for (final row in exercises)
          RecordRow(
            isHour: false,
            lead: '${dates.number(row.last)} kg',
            title: row.name,
            sub:
                '${dates.day(row.lastDate)}, '
                '${l10n.sessionsCount(row.sessions)}',
            trailing: RowNote(l10n.bestLoad(dates.number(row.best))),
            onTap: () => onOpen(row),
          ),
      ],
    );
  }
}

/// A trainer reads the exercises of one client.
class ClientProgressPage extends StatelessWidget {
  const ClientProgressPage({
    required this.desk,
    required this.clientId,
    required this.clientName,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    return Loader(
      load: () => loadProgress(desk.api, clientId),
      builder: (context, rows, reload) => PageFrame(
        eyebrow: clientName,
        title: context.l10n.exercises,
        lead: context.l10n.exercisesLead,
        children: [
          ExerciseList(
            exercises: rows,
            onOpen: (row) => open<void>(
              context,
              TrendPage(desk: desk, exercise: row, clientId: clientId),
            ),
          ),
        ],
      ),
    );
  }
}

/// One exercise over time.
class TrendPage extends StatelessWidget {
  const TrendPage({
    required this.desk,
    required this.exercise,
    this.clientId,
    super.key,
  });

  final Desk desk;
  final ExerciseProgress exercise;
  final String? clientId;

  @override
  Widget build(BuildContext context) {
    return Loader(
      load: () async => ExerciseProgress.fromJson(
        await desk.api.get(
          '${progressPath(clientId)}/${Uri.encodeComponent(exercise.key)}',
        ),
      ),
      builder: (context, data, reload) => TrendView(exercise: data),
    );
  }
}

class TrendView extends StatelessWidget {
  const TrendView({required this.exercise, super.key});

  final ExerciseProgress exercise;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final points = exercise.points;
    if (points.length < trendAfter) {
      return PageFrame(
        eyebrow: exercise.name,
        title: l10n.moreSessions(trendAfter - points.length),
        lead: l10n.trendAfterThree,
        children: [for (final point in points.reversed) _row(context, point)],
      );
    }
    final first = points.first;
    final last = points.last;
    final weeks = (last.date.difference(first.date).inDays / 7).round();
    return PageFrame(
      eyebrow: exercise.name,
      title: first.load == last.load
          ? '${dates.number(last.load)} kg'
          : l10n.fromTo(dates.number(first.load), dates.number(last.load)),
      lead: weeks < 1 ? l10n.inOneWeek : l10n.inWeeks(weeks),
      children: [
        Semantics(
          label: l10n.trendLabel(
            dates.number(first.load),
            dates.number(last.load),
          ),
          child: SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(painter: _Line(points)),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = points.length - 1; i >= 0; i--)
          _row(
            context,
            points[i],
            note: i == 0
                ? l10n.first
                : _change(dates, points[i - 1].kilos, points[i].kilos),
          ),
      ],
    );
  }

  static String _change(Dates dates, double before, double after) {
    final change = loadChange(before, after);
    return change.isEmpty ? '' : '${dates.number(change)} kg';
  }

  Widget _row(BuildContext context, ProgressPoint point, {String note = ''}) {
    return RecordRow(
      isHour: false,
      lead: '${context.dates.number(point.load)} kg',
      title: context.dates.day(point.date),
      sub: point.solo ? context.l10n.soloDay : context.l10n.reps(point.reps),
      trailing: note.isEmpty ? null : RowNote(note),
    );
  }
}

class _Line extends CustomPainter {
  const _Line(this.points);

  final List<ProgressPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    final loads = [for (final point in points) point.kilos];
    final low = loads.reduce((a, b) => a < b ? a : b);
    final high = loads.reduce((a, b) => a > b ? a : b);
    final start = points.first.date.millisecondsSinceEpoch;
    final span = points.last.date.millisecondsSinceEpoch - start;
    final path = Path();
    for (final (index, point) in points.indexed) {
      final along = span == 0
          ? index / (points.length - 1)
          : (point.date.millisecondsSinceEpoch - start) / span;
      final up = high == low ? 0.5 : (point.kilos - low) / (high - low);
      final at = Offset(
        4 + along * (size.width - 8),
        size.height - 4 - up * (size.height - 8),
      );
      index == 0 ? path.moveTo(at.dx, at.dy) : path.lineTo(at.dx, at.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Line old) => old.points != points;
}
