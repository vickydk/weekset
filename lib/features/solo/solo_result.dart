import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../schedule/domain/log.dart';
import 'solo.dart';

/// What the client did alone. The trainer reads it and cannot change it.
class SoloResultPage extends StatelessWidget {
  const SoloResultPage({
    required this.desk,
    required this.clientId,
    required this.date,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final DateTime date;

  Future<(SoloLog?,)> _load() async {
    // A day can still be finished until the end of the next one.
    for (final back in const [0, 1]) {
      final day = localDate(DateTime(date.year, date.month, date.day - back));
      final plan = await loadPlan(desk.api, day, clientId: clientId);
      if (plan == null || !plan.logged) continue;
      return (
        SoloLog.fromJson(await desk.api.get('/v1/solo-plans/${plan.id}/log')),
      );
    }
    return (null,);
  }

  @override
  Widget build(BuildContext context) => Loader(
    load: _load,
    builder: (context, data, reload) =>
        SoloResultView(log: data.$1 ?? const SoloLog(), date: date),
  );
}

class SoloResultView extends StatelessWidget {
  const SoloResultView({required this.log, required this.date, super.key});

  final SoloLog log;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: '${l10n.soloDay}, ${context.dates.day(date)}',
      title: log.exercises.isEmpty
          ? l10n.nothingLogged
          : l10n.exercisesDone(log.done, log.exercises.length),
      lead: log.exercises.isEmpty ? '' : l10n.readOnly,
      actions: [
        PrimaryButton(
          label: l10n.done,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      children: [
        for (final row in log.exercises)
          RecordRow(
            isHour: false,
            lead: l10n.partOf(_done(row), row.sets.length),
            title: row.name,
            sub: _done(row) == row.sets.length
                ? l10n.allSetsDone
                : _done(row) == 0
                ? l10n.notDone
                : l10n.setsDone(_done(row), row.sets.length),
          ),
        if (log.note.isNotEmpty) Text(log.note, style: rowQuiet),
      ],
    );
  }

  static int _done(LogExercise row) => row.sets.where((set) => set.done).length;
}
