import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/auth_api.dart';
import '../exercise/demo_loop.dart';
import '../exercise/movement.dart';
import '../progress/progress_pages.dart';
import '../schedule/domain/log.dart';
import 'solo.dart';

class _Day {
  const _Day(this.plan, this.movements, this.log, {this.unsent = false});

  final SoloPlan? plan;
  final List<Movement> movements;
  final SoloLog log;
  final bool unsent;
}

/// What the client trains alone today. Every tick is kept on the phone first,
/// so a lost signal loses nothing.
class SoloDayPage extends StatelessWidget {
  const SoloDayPage({required this.desk, required this.trainerName, super.key});

  final Desk desk;
  final String trainerName;

  Future<_Day> _load() async {
    final plan = await loadPlan(desk.api, localDate(desk.now()));
    if (plan == null) return const _Day(null, [], SoloLog());
    var movements = const <Movement>[];
    try {
      movements = await loadMovements(desk.api);
    } on Object {
      // The plan works without its loops.
    }
    final draft = await SoloDraft(desk.store, desk.person.id, plan.id).read();
    if (draft != null) return _Day(plan, movements, draft.$1, unsent: true);
    try {
      final saved = SoloLog.fromJson(
        await desk.api.get('/v1/solo-plans/${plan.id}/log'),
      );
      if (saved.exercises.isNotEmpty) return _Day(plan, movements, saved);
    } on AuthException catch (err) {
      if (err.status != 404) rethrow;
    }
    return _Day(plan, movements, await _start(plan));
  }

  /// The first page of a day, with the last load of each exercise filled in.
  Future<SoloLog> _start(SoloPlan plan) async {
    final loads = <String, String>{};
    try {
      for (final row in await loadProgress(desk.api, null)) {
        loads[row.name.toLowerCase()] = row.last;
      }
    } on Object {
      // The client can type the load.
    }
    return SoloLog(
      exercises: [
        for (final item in plan.items)
          LogExercise(
            name: item.name,
            sets: [
              for (var i = 0; i < item.sets; i++)
                LogSet(
                  reps: item.reps,
                  load: loads[item.name.toLowerCase()] ?? '0',
                  done: false,
                ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader(
      load: _load,
      builder: (context, day, reload) {
        final plan = day.plan;
        if (plan == null) {
          return PageFrame(
            title: l10n.noSoloToday,
            lead: l10n.noSoloLead(trainerName),
          );
        }
        return _SoloDay(
          desk: desk,
          plan: plan,
          movements: day.movements,
          log: day.log,
          unsent: day.unsent,
          trainerName: trainerName,
        );
      },
    );
  }
}

class _SoloDay extends StatefulWidget {
  const _SoloDay({
    required this.desk,
    required this.plan,
    required this.movements,
    required this.log,
    required this.unsent,
    required this.trainerName,
  });

  final Desk desk;
  final SoloPlan plan;
  final List<Movement> movements;
  final SoloLog log;
  final bool unsent;
  final String trainerName;

  @override
  State<_SoloDay> createState() => _SoloDayState();
}

class _SoloDayState extends State<_SoloDay> with Acting {
  late SoloLog _log = widget.log;
  late bool _unsent = widget.unsent;
  bool _finished = false;
  int? _at;
  Future<void> _sending = Future.value();

  SoloDraft get _draft =>
      SoloDraft(widget.desk.store, widget.desk.person.id, widget.plan.id);

  /// Phone first, then the API. The sends follow each other, so an older tick
  /// never lands on a newer one.
  Future<bool> _save({bool finished = false}) async {
    final log = _log;
    await _draft.write(log, finished: finished);
    final before = _sending;
    var arrived = false;
    final mine = () async {
      await before;
      try {
        await widget.desk.api.put(
          '/v1/solo-plans/${widget.plan.id}/log',
          log.body(finished: finished),
        );
        arrived = true;
        if (identical(log, _log)) await _draft.remove();
      } on AuthException catch (err) {
        if (err.status == 409 && mounted) {
          refuse(errorText(context.l10n, err));
        }
      } on Object {
        // It stays on the phone and is sent again later.
      }
    }();
    _sending = mine;
    await mine;
    if (mounted && identical(log, _log)) setState(() => _unsent = !arrived);
    return arrived;
  }

  void _change(int exercise, int set, LogSet next) {
    setState(() {
      _log = SoloLog(
        note: _log.note,
        exercises: [
          for (final (i, row) in _log.exercises.indexed)
            if (i != exercise)
              row
            else
              LogExercise(
                name: row.name,
                sets: [
                  for (final (j, old) in row.sets.indexed)
                    j == set ? next : old,
                ],
              ),
        ],
      );
    });
    _save();
  }

  Future<void> _finish() async {
    setState(() {
      busy = true;
      _at = null;
    });
    await _save(finished: true);
    widget.desk.changes.ring();
    if (!mounted) return;
    setState(() {
      busy = false;
      _finished = true;
    });
  }

  Movement _movement(SoloItem item) => widget.movements.firstWhere(
    (row) => row.slug == item.slug,
    orElse: () => Movement(slug: item.slug, name: item.name),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = widget.plan.items;
    if (_finished) {
      return PageFrame(
        eyebrow: l10n.soloDay,
        title: l10n.exercisesDone(_log.done, items.length),
        lead: _unsent
            ? l10n.savedNotSent
            : l10n.soloFinishedLead(widget.trainerName),
        error: error,
        actions: [
          PrimaryButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context),
          ),
          TextLink(
            label: l10n.changeIt,
            onPressed: () => setState(() => _finished = false),
          ),
        ],
      );
    }
    final at = _at;
    if (at != null && at < items.length && at < _log.exercises.length) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) setState(() => _at = null);
        },
        child: _exercise(context, at),
      );
    }
    return PageFrame(
      eyebrow: context.dates.day(widget.desk.now()),
      title: l10n.trainAlone,
      lead: l10n.soloLead(widget.trainerName),
      error: error,
      actions: [
        PrimaryButton(
          label: _log.exercises.any((row) => row.sets.any((set) => set.done))
              ? l10n.finishDay
              : l10n.start,
          onPressed: busy
              ? null
              : _log.exercises.any((row) => row.sets.any((set) => set.done))
              ? _finish
              : () => setState(() => _at = 0),
        ),
      ],
      children: [
        for (final (index, item) in items.indexed)
          RecordRow(
            isHour: false,
            lead: '${index + 1}',
            title: item.name,
            sub: soloItemText(l10n, item),
            trailing: index < _log.exercises.length
                ? RowNote(
                    '${_log.exercises[index].sets.where((set) => set.done).length}'
                    '/${item.sets}',
                  )
                : null,
            onTap: () => setState(() => _at = index),
          ),
        if (_unsent) Text(l10n.savedNotSent, style: rowQuiet),
      ],
    );
  }

  Widget _exercise(BuildContext context, int at) {
    final l10n = context.l10n;
    final items = widget.plan.items;
    final item = items[at];
    final sets = _log.exercises[at].sets;
    final done = sets.where((set) => set.done).length;
    final last = at == items.length - 1;
    return PageFrame(
      key: ValueKey(at),
      eyebrow: l10n.stepOf(at + 1, items.length),
      title: item.name,
      lead: last ? l10n.tickSets : l10n.nextIs(items[at + 1].name),
      error: error,
      actions: [
        PrimaryButton(
          label: last ? l10n.finishDay : l10n.nextExercise,
          onPressed: busy
              ? null
              : last
              ? _finish
              : () => setState(() => _at = at + 1),
        ),
        TextLink(
          label: l10n.backToPlan,
          onPressed: () => setState(() => _at = null),
        ),
      ],
      children: [
        DemoLoop(movement: _movement(item)),
        Text(
          '${l10n.setsDone(done, sets.length)} ${l10n.restSeconds(item.rest)}',
          style: rowQuiet,
        ),
        const SizedBox(height: 8),
        for (final (index, set) in sets.indexed)
          SetTile(
            index: index,
            set: set,
            onChanged: (next) => _change(at, index, next),
            onTick: () => _change(at, index, set.copyWith(done: !set.done)),
          ),
        if (_unsent) Text(l10n.savedNotSent, style: rowQuiet),
      ],
    );
  }
}

/// One set with its load. Tapping the text ticks it, or edits it in a log.
class SetTile extends StatelessWidget {
  const SetTile({
    required this.index,
    required this.set,
    required this.onChanged,
    this.onTick,
    this.onEdit,
    super.key,
  });

  final int index;
  final LogSet set;
  final ValueChanged<LogSet> onChanged;
  final VoidCallback? onTick;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.setNumber(index + 1), style: rowQuiet),
        Text(l10n.setText(dates.number(set.load), set.reps), style: rowTitle),
        if (onTick != null)
          Text(
            set.done ? l10n.done : l10n.notDone,
            style: rowQuiet.copyWith(
              color: set.done ? AppColors.lime : AppColors.muted,
            ),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                enabled: true,
                checked: onTick == null ? null : set.done,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onTick ?? onEdit,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                    child: text,
                  ),
                ),
              ),
            ),
            for (final step in const [-2.5, 2.5])
              TextButton(
                onPressed: () =>
                    onChanged(set.copyWith(load: stepLoad(set.load, step))),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.lime,
                  minimumSize: const Size(56, 48),
                ),
                child: Semantics(
                  label: step < 0 ? l10n.lessLoad : l10n.moreLoad,
                  excludeSemantics: true,
                  child: Text('${step < 0 ? '−' : '+'}${dates.number('2.5')}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
