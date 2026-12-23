import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../balance/trainer_balance.dart';
import '../exercise/demo_loop.dart';
import '../exercise/movement.dart';
import 'solo.dart';
import 'solo_result.dart';

/// The trainer writes what a client trains alone on one date.
class AssignSoloPage extends StatefulWidget {
  const AssignSoloPage({
    required this.desk,
    required this.clientId,
    required this.clientName,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String clientName;

  @override
  State<AssignSoloPage> createState() => _AssignSoloPageState();
}

class _AssignSoloPageState extends State<AssignSoloPage> {
  late DateTime _date = _tomorrow();

  DateTime _tomorrow() {
    final now = widget.desk.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  Future<void> _pickDate() async {
    final now = widget.desk.now();
    final picked = await showDatePicker(
      context: context,
      locale: Localizations.maybeLocaleOf(context),
      initialDate: _date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year, now.month, now.day + 90),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) => Loader(
    key: ValueKey(_date),
    load: () async => (
      await loadPlan(
        widget.desk.api,
        localDate(_date),
        clientId: widget.clientId,
      ),
    ),
    builder: (context, data, reload) => _Assign(
      desk: widget.desk,
      clientId: widget.clientId,
      clientName: widget.clientName,
      date: _date,
      plan: data.$1,
      onDate: _pickDate,
    ),
  );
}

class _Assign extends StatefulWidget {
  const _Assign({
    required this.desk,
    required this.clientId,
    required this.clientName,
    required this.date,
    required this.plan,
    required this.onDate,
  });

  final Desk desk;
  final String clientId;
  final String clientName;
  final DateTime date;
  final SoloPlan? plan;
  final VoidCallback onDate;

  @override
  State<_Assign> createState() => _AssignState();
}

class _AssignState extends State<_Assign> with Acting {
  late List<SoloItem> _items = widget.plan?.items ?? const [];
  late bool _logged = widget.plan?.logged ?? false;

  Future<void> _edit(int? index) async {
    var item = index == null ? null : _items[index];
    if (item == null) {
      final movement = await open<Movement>(
        context,
        LibraryPage(desk: widget.desk),
      );
      if (movement == null || !mounted) return;
      item = SoloItem(
        slug: movement.slug,
        name: movement.name,
        reps: soloUnit(movement.slug) == SoloUnit.reps ? 8 : 40,
      );
    }
    final next = await open<(SoloItem?,)>(
      context,
      SoloItemPage(item: item, isNew: index == null),
    );
    if (next == null || !mounted) return;
    setState(() {
      final saved = next.$1;
      final rows = [..._items];
      if (index == null) {
        if (saved != null) rows.add(saved);
      } else if (saved == null) {
        rows.removeAt(index);
      } else {
        rows[index] = saved;
      }
      _items = rows;
    });
  }

  Future<void> _save() async {
    if (_logged) {
      final sure = await open<bool>(
        context,
        LoggedPlanPage(
          desk: widget.desk,
          clientId: widget.clientId,
          clientName: widget.clientName,
          date: widget.date,
        ),
      );
      if (sure != true || !mounted) return;
    }
    final done = await act(
      () => widget.desk.api.post('/v1/solo-plans', {
        'client_user_id': widget.clientId,
        'plan_date': localDate(widget.date),
        'items': [for (final row in _items) row.toJson()],
        'replace_logged': _logged,
      }),
    );
    widget.desk.changes.ring();
    if (!mounted) return;
    if (done) {
      say(context, context.l10n.soloAssigned);
      Navigator.pop(context);
      return;
    }
    // The client may have logged it meanwhile. The next try asks first.
    try {
      final plan = await loadPlan(
        widget.desk.api,
        localDate(widget.date),
        clientId: widget.clientId,
      );
      if (mounted) setState(() => _logged = plan?.logged ?? false);
    } on Object {
      // The first error says enough.
    }
  }

  Future<void> _remove() async {
    final done = await act(
      () => widget.desk.api.delete(
        '/v1/solo-plans?client_id=${widget.clientId}'
        '&date=${localDate(widget.date)}',
      ),
    );
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    return PageFrame(
      eyebrow: l10n.soloDay,
      title: dates.weekday(widget.date),
      lead: l10n.assignLead(firstName(widget.clientName)),
      error: error,
      actions: [
        if (_items.isEmpty)
          PrimaryButton(
            label: l10n.addFromLibrary,
            onPressed: () => _edit(null),
          )
        else ...[
          PrimaryButton(
            label: widget.plan == null ? l10n.assignDay : l10n.savePlan,
            onPressed: busy ? null : _save,
          ),
          TextLink(label: l10n.addFromLibrary, onPressed: () => _edit(null)),
        ],
        if (widget.plan != null && !_logged)
          TextLink(
            label: l10n.removeDay,
            ends: true,
            onPressed: busy ? null : _remove,
          ),
      ],
      children: [
        ValueRow(
          label: l10n.changeDate,
          value: dates.day(widget.date),
          onTap: widget.onDate,
        ),
        if (_logged)
          LinkRow(
            title: l10n.alreadyLogged(firstName(widget.clientName)),
            sub: l10n.seeWhatWasDone,
            onTap: () => open<void>(
              context,
              SoloResultPage(
                desk: widget.desk,
                clientId: widget.clientId,
                date: widget.date,
              ),
            ),
          ),
        for (final (index, item) in _items.indexed)
          RecordRow(
            isHour: false,
            lead: '${index + 1}',
            title: item.name,
            sub: soloItemText(l10n, item),
            onTap: () => _edit(index),
          ),
      ],
    );
  }
}

/// A finished day keeps its log. The trainer confirms the new plan first.
class LoggedPlanPage extends StatelessWidget {
  const LoggedPlanPage({
    required this.desk,
    required this.clientId,
    required this.clientName,
    required this.date,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String clientName;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: '${l10n.soloDay}, ${context.dates.day(date)}',
      title: l10n.alreadyLogged(firstName(clientName)),
      lead: l10n.alreadyLoggedLead,
      actions: [
        PrimaryButton(
          label: l10n.changePlan,
          onPressed: () => Navigator.pop(context, true),
        ),
        CardButton(
          label: l10n.keepIt,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
    );
  }
}

/// The movements Weekset has.
class LibraryPage extends StatelessWidget {
  const LibraryPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => Loader(
    load: () => loadMovements(desk.api),
    builder: (context, rows, reload) => PageFrame(
      eyebrow: context.l10n.library,
      title: context.l10n.movements(rows.length),
      lead: context.l10n.libraryLead,
      children: [
        for (final row in rows)
          LinkRow(
            title: row.name,
            trailing: row.hasLoop ? RowNote(context.l10n.loop) : null,
            onTap: () async {
              final picked = await open<bool>(
                context,
                MovementPage(movement: row),
              );
              if (picked == true && context.mounted) {
                Navigator.pop(context, row);
              }
            },
          ),
      ],
    ),
  );
}

/// Shows a movement before it is chosen.
class MovementPage extends StatelessWidget {
  const MovementPage({required this.movement, super.key});

  final Movement movement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final known = movement.hasLoop || movement.cue(l10n.localeName).isNotEmpty;
    return PageFrame(
      eyebrow: l10n.library,
      title: movement.name,
      lead: known ? '' : l10n.noLoopYet,
      actions: [
        PrimaryButton(
          label: l10n.chooseMovement,
          onPressed: () => Navigator.pop(context, true),
        ),
        TextLink(
          label: l10n.chooseAnother,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      children: [DemoLoop(movement: movement)],
    );
  }
}

/// Sets, reps and rest of one movement. Pops the item, or an empty record to
/// remove it.
class SoloItemPage extends StatefulWidget {
  const SoloItemPage({required this.item, this.isNew = false, super.key});

  final SoloItem item;
  final bool isNew;

  @override
  State<SoloItemPage> createState() => _SoloItemPageState();
}

class _SoloItemPageState extends State<SoloItemPage> {
  late int _sets = widget.item.sets;
  late int _reps = widget.item.reps;
  late int _rest = widget.item.rest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final unit = soloUnit(widget.item.slug);
    final step = unit == SoloUnit.reps ? 1 : 5;
    return PageFrame(
      eyebrow: l10n.soloDay,
      title: widget.item.name,
      lead: l10n.soloItemLead,
      actions: [
        PrimaryButton(
          label: widget.isNew ? l10n.addToDay : l10n.saveExercise,
          onPressed: () => Navigator.pop<(SoloItem?,)>(context, (
            SoloItem(
              slug: widget.item.slug,
              name: widget.item.name,
              sets: _sets,
              reps: _reps,
              rest: _rest,
            ),
          )),
        ),
        TextLink(
          label: widget.isNew ? l10n.cancel : l10n.removeExercise,
          ends: !widget.isNew,
          onPressed: () => widget.isNew
              ? Navigator.pop(context)
              : Navigator.pop<(SoloItem?,)>(context, (null,)),
        ),
      ],
      children: [
        _row(
          l10n.setsLabel,
          '$_sets',
          (by) => _sets = (_sets + by).clamp(1, 10),
        ),
        _row(
          switch (unit) {
            SoloUnit.reps => l10n.repsLabel,
            SoloUnit.seconds => l10n.secondsLabel,
            SoloUnit.steps => l10n.stepsLabel,
          },
          '$_reps',
          (by) => _reps = (_reps + by * step).clamp(1, 100),
        ),
        _row(
          l10n.restLabel,
          l10n.seconds(_rest),
          (by) => _rest = (_rest + by * 15).clamp(0, 600),
        ),
      ],
    );
  }

  Widget _row(String label, String value, void Function(int by) change) =>
      LinkRow(
        title: value,
        sub: label,
        trailing: StepButtons(
          less: '${context.l10n.less}: $label',
          more: '${context.l10n.more}: $label',
          onLess: () => setState(() => change(-1)),
          onMore: () => setState(() => change(1)),
        ),
      );
}
