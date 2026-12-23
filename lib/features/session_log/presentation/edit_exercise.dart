import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../schedule/domain/log.dart';
import '../../solo/solo_day.dart';

/// What the trainer did with one exercise.
sealed class ExerciseChange {
  const ExerciseChange();
}

class SaveExercise extends ExerciseChange {
  const SaveExercise(this.exercise);
  final LogExercise exercise;
}

class MoveExerciseUp extends ExerciseChange {
  const MoveExerciseUp(this.exercise);
  final LogExercise exercise;
}

class RemoveExercise extends ExerciseChange {
  const RemoveExercise();
}

/// The sets of one exercise. One tap changes a load by 2.5 kg. Tapping a set
/// opens it to type.
class EditExercisePage extends StatefulWidget {
  const EditExercisePage({
    required this.clientName,
    required this.exercise,
    this.last = '',
    this.isNew = false,
    this.canMoveUp = false,
    super.key,
  });

  final String clientName;
  final LogExercise exercise;
  final String last;
  final bool isNew;
  final bool canMoveUp;

  @override
  State<EditExercisePage> createState() => _EditExercisePageState();
}

class _EditExercisePageState extends State<EditExercisePage> {
  late final List<LogSet> _sets = [...widget.exercise.sets];

  LogExercise get _exercise =>
      LogExercise(name: widget.exercise.name, sets: _sets);

  Future<void> _type(int index) async {
    final next = await open<(LogSet?,)>(
      context,
      EditSetPage(
        eyebrow: widget.exercise.name,
        number: index + 1,
        set: _sets[index],
        canRemove: _sets.length > 1,
      ),
    );
    if (next == null || !mounted) return;
    setState(() {
      final set = next.$1;
      set == null ? _sets.removeAt(index) : _sets[index] = set;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: widget.clientName,
      title: widget.exercise.name,
      lead: widget.last,
      actions: [
        PrimaryButton(
          label: widget.isNew ? l10n.addToLog : l10n.saveExercise,
          onPressed: () =>
              Navigator.pop<ExerciseChange>(context, SaveExercise(_exercise)),
        ),
        TextLink(
          label: l10n.duplicateSet,
          onPressed: _sets.length >= 20
              ? null
              : () => setState(() => _sets.add(_sets.last)),
        ),
      ],
      children: [
        for (final (index, set) in _sets.indexed)
          SetTile(
            index: index,
            set: set,
            onChanged: (next) => setState(() => _sets[index] = next),
            onEdit: () => _type(index),
          ),
        Text(l10n.tapSetToType, style: rowQuiet),
        if (widget.canMoveUp)
          TextLink(
            label: l10n.moveUp,
            onPressed: () => Navigator.pop<ExerciseChange>(
              context,
              MoveExerciseUp(_exercise),
            ),
          ),
        if (!widget.isNew)
          TextLink(
            label: l10n.removeExercise,
            ends: true,
            onPressed: () =>
                Navigator.pop<ExerciseChange>(context, const RemoveExercise()),
          ),
      ],
    );
  }
}

/// Types one set. Pops the set, or an empty record to remove it.
class EditSetPage extends StatefulWidget {
  const EditSetPage({
    required this.eyebrow,
    required this.number,
    required this.set,
    this.canRemove = false,
    super.key,
  });

  final String eyebrow;
  final int number;
  final LogSet set;
  final bool canRemove;

  @override
  State<EditSetPage> createState() => _EditSetPageState();
}

class _EditSetPageState extends State<EditSetPage> with Acting {
  final _load = TextEditingController();
  late final _reps = TextEditingController(text: '${widget.set.reps}');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "47,5" in Bahasa Indonesia.
    if (_load.text.isEmpty) _load.text = context.dates.number(widget.set.load);
  }

  @override
  void dispose() {
    _load.dispose();
    _reps.dispose();
    super.dispose();
  }

  void _save() {
    final load = parseLoad(_load.text);
    final reps = int.tryParse(_reps.text.trim());
    if (load == null) return refuse(context.l10n.checkLoad);
    if (reps == null || reps < 1 || reps > 100) {
      return refuse(context.l10n.checkReps);
    }
    Navigator.pop<(LogSet?,)>(context, (
      widget.set.copyWith(load: load, reps: reps),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: widget.eyebrow,
      title: l10n.setNumber(widget.number),
      error: error,
      actions: [
        PrimaryButton(label: l10n.saveSet, onPressed: _save),
        if (widget.canRemove)
          TextLink(
            label: l10n.removeSet,
            ends: true,
            onPressed: () => Navigator.pop<(LogSet?,)>(context, (null,)),
          ),
      ],
      children: [
        AppTextField(
          label: l10n.loadKg,
          hint: context.dates.number('52.5'),
          controller: _load,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.repsLabel,
          hint: '6',
          controller: _reps,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}
