import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/auth_api.dart';
import '../../schedule/session_log.dart';

/// Stores the log. [seen] is the version an edit started from, and null for a
/// first log.
typedef SaveLog =
    Future<void> Function(
      String note,
      List<LogExercise> exercises,
      String? seen,
    );

/// The PT writes one session. An existing log is read before it can be edited,
/// so a save never replaces a log the PT has not seen.
class SessionLogScreen extends StatefulWidget {
  const SessionLogScreen({
    required this.title,
    required this.onSave,
    this.onLoad,
    super.key,
  });

  final String title;
  final SaveLog onSave;

  /// Set when the session already has a log.
  final Future<SessionLogView> Function()? onLoad;

  @override
  State<SessionLogScreen> createState() => _SessionLogScreenState();
}

class _SessionLogScreenState extends State<SessionLogScreen> {
  final _note = TextEditingController();
  List<_ExerciseDraft> _exercises = [];
  String? _seen;
  String? _error;
  bool _loading = false;
  bool _saving = false;
  bool _conflict = false;

  /// What the form held when it opened, to know whether anything was typed.
  String _opened = '';

  @override
  void initState() {
    super.initState();
    if (widget.onLoad == null) {
      _exercises = [_ExerciseDraft.empty()];
      _opened = _typed();
    } else {
      _loading = true;
      _load();
    }
  }

  @override
  void dispose() {
    _note.dispose();
    _clear();
    super.dispose();
  }

  String _typed() => [
    _note.text,
    for (final exercise in _exercises) ...[
      exercise.name.text,
      for (final set in exercise.sets) '${set.reps.text} x ${set.load.text}',
    ],
  ].join('\n');

  void _clear() {
    for (final exercise in _exercises) {
      exercise.dispose();
    }
  }

  Future<void> _load() async {
    try {
      final log = await widget.onLoad!();
      if (!mounted) return;
      setState(() {
        _clear();
        _note.text = log.note;
        _exercises = [
          for (final exercise in log.exercises) _ExerciseDraft.from(exercise),
        ];
        _seen = log.updatedAt;
        _opened = _typed();
        _loading = false;
        _conflict = false;
        _error = null;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'The saved log did not load.';
      });
    }
  }

  /// Null and an error on the screen when something is missing.
  List<LogExercise>? _read() {
    final out = <LogExercise>[];
    for (final draft in _exercises) {
      final name = draft.name.text.trim();
      if (name.isEmpty) {
        _error = 'Name each exercise, or remove it.';
        return null;
      }
      final sets = <LogSet>[];
      for (final (index, set) in draft.sets.indexed) {
        final reps = int.tryParse(set.reps.text.trim()) ?? 0;
        final load = parseLoad(set.load.text);
        if (reps < 1 || load == null) {
          _error = 'Check the reps and load of $name, set ${index + 1}.';
          return null;
        }
        sets.add(LogSet(reps: reps, load: load));
      }
      out.add(LogExercise(name: name, sets: sets));
    }
    if (out.isEmpty && _note.text.trim().isEmpty) {
      _error = 'Add an exercise or a note.';
      return null;
    }
    return out;
  }

  Future<void> _save() async {
    final exercises = _read();
    if (exercises == null) {
      setState(() {});
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_note.text.trim(), exercises, _seen);
      if (mounted) Navigator.pop(context, true);
    } on AuthException catch (err) {
      if (!mounted) return;
      final logChanged =
          err.message == 'log has changed' ||
          err.message == 'log already exists';
      setState(() {
        _saving = false;
        _conflict = logChanged;
        _error = logChanged
            ? widget.onLoad == null
                  ? 'This session already has a log. Go back and open it.'
                  : 'This log was saved somewhere else. Nothing was replaced.'
            : err.message;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Not saved. Check the connection and try again.';
      });
    }
  }

  void _addSet(_ExerciseDraft exercise) {
    setState(() => exercise.addSet());
  }

  void _removeSet(_ExerciseDraft exercise, _SetDraft set) {
    setState(() => exercise.sets.remove(set));
    set.dispose();
  }

  void _removeExercise(_ExerciseDraft exercise) {
    setState(() => _exercises.remove(exercise));
    exercise.dispose();
  }

  Future<void> _leave() async {
    if (_typed() == _opened) {
      Navigator.pop(context, false);
      return;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Leave without saving?',
          style: TextStyle(color: AppColors.paper),
        ),
        content: const Text(
          'What you typed here is not kept.',
          style: TextStyle(color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep writing'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final unread = widget.onLoad != null && _seen == null;
    return PopScope<bool>(
      canPop: _loading || unread,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.charcoal,
          foregroundColor: AppColors.paper,
          title: Text(widget.title),
        ),
        body: SafeArea(
          child: _loading
              ? const Center(child: Text('Loading the log'))
              : unread
              ? _failed()
              : _form(),
        ),
      ),
    );
  }

  Widget _failed() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          EmptyState(
            title: _error ?? 'The saved log did not load.',
            message: 'It is still there. Editing waits until it can be read.',
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Try again',
            onPressed: () {
              setState(() => _loading = true);
              _load();
            },
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              for (final exercise in _exercises)
                _ExerciseCard(
                  key: ObjectKey(exercise),
                  exercise: exercise,
                  onAddSet: () => _addSet(exercise),
                  onRemoveSet: (set) => _removeSet(exercise, set),
                  onRemove: () => _removeExercise(exercise),
                ),
              SecondaryButton(
                label: 'Add exercise',
                onPressed: () =>
                    setState(() => _exercises.add(_ExerciseDraft.empty())),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Note',
                hint: 'How it went',
                controller: _note,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            children: [
              if (_error != null) ...[
                Text(_error!, style: const TextStyle(color: AppColors.clay)),
                const SizedBox(height: 8),
              ],
              if (_conflict && widget.onLoad != null)
                SecondaryButton(
                  label: 'Load the saved log',
                  onPressed: () {
                    setState(() => _loading = true);
                    _load();
                  },
                ),
              PrimaryButton(
                label: _saving ? 'Saving' : 'Save log',
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onRemove,
    super.key,
  });

  final _ExerciseDraft exercise;
  final VoidCallback onAddSet;
  final ValueChanged<_SetDraft> onRemoveSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Exercise',
            hint: 'squat',
            controller: exercise.name,
          ),
          for (final (index, set) in exercise.sets.indexed)
            Padding(
              key: ObjectKey(set),
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Set ${index + 1} reps',
                      hint: '5',
                      controller: set.reps,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Load kg',
                      hint: '40',
                      controller: set.load,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                    ),
                  ),
                  if (exercise.sets.length > 1)
                    IconButton(
                      tooltip: 'Remove set ${index + 1}',
                      onPressed: () => onRemoveSet(set),
                      icon: const Icon(Icons.close, color: AppColors.muted),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          // Wraps on a narrow phone or with large text.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton(onPressed: onAddSet, child: const Text('Add set')),
                TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(foregroundColor: AppColors.clay),
                  child: const Text('Remove exercise'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseDraft {
  _ExerciseDraft(this.name, this.sets);

  factory _ExerciseDraft.empty() =>
      _ExerciseDraft(TextEditingController(), [_SetDraft('', '')]);

  factory _ExerciseDraft.from(LogExercise exercise) => _ExerciseDraft(
    TextEditingController(text: exercise.name),
    [for (final set in exercise.sets) _SetDraft('${set.reps}', set.load)],
  );

  final TextEditingController name;
  final List<_SetDraft> sets;

  /// The next set starts as a copy of the last one.
  void addSet() {
    final last = sets.isEmpty ? null : sets.last;
    sets.add(_SetDraft(last?.reps.text ?? '', last?.load.text ?? ''));
  }

  void dispose() {
    name.dispose();
    for (final set in sets) {
      set.dispose();
    }
  }
}

class _SetDraft {
  _SetDraft(String reps, String load)
    : reps = TextEditingController(text: reps),
      load = TextEditingController(text: load);

  final TextEditingController reps;
  final TextEditingController load;

  void dispose() {
    reps.dispose();
    load.dispose();
  }
}
