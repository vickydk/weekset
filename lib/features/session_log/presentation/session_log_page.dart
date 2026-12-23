import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/auth_api.dart';
import '../../balance/balance.dart';
import '../../profile/goal_page.dart';
import '../../progress/history_page.dart';
import '../../schedule/domain/booking.dart';
import '../../schedule/domain/log.dart';
import '../../schedule/trainer/trainer_session.dart';
import '../drafts.dart';
import 'edit_exercise.dart';

/// The last load of one exercise of this client.
class LastLoad {
  const LastLoad({required this.name, required this.load, this.reps = 0});

  final String name;
  final String load;
  final int reps;
}

/// What the log starts from.
class LogStart {
  const LogStart({
    required this.log,
    this.source = 'empty',
    this.lastLoads = const [],
    this.askLimits = false,
    this.profile = const TrainingProfile(),
    this.balance,
    this.draft,
  });

  final SessionLog log;

  /// `existing`, `last_session` or `empty`.
  final String source;
  final List<LastLoad> lastLoads;

  /// The limits are old or were never asked.
  final bool askLimits;
  final TrainingProfile profile;
  final Balance? balance;
  final LogDraft? draft;

  LastLoad? lastOf(String name) {
    for (final row in lastLoads) {
      if (row.name.toLowerCase() == name.toLowerCase()) return row;
    }
    return null;
  }
}

/// Writes one session in a minute: the last one is copied, and the trainer
/// changes what was different.
class SessionLogPage extends StatelessWidget {
  const SessionLogPage({required this.desk, required this.booking, super.key});

  final Desk desk;
  final Booking booking;

  LogDrafts get _drafts => LogDrafts(desk.store, desk.person.id);

  Future<LogStart> _load() async {
    final draft = await _drafts.read(booking.id);
    final Map<String, dynamic> json;
    try {
      json = await desk.api.get('/v1/bookings/${booking.id}/log-draft');
    } on AuthException {
      if (draft == null) rethrow;
      return LogStart(log: draft.log, draft: draft);
    } on Object {
      // Without a signal the trainer can still write on this phone.
      return LogStart(log: draft?.log ?? const SessionLog(), draft: draft);
    }
    Future<TrainingProfile> profile() async {
      try {
        return TrainingProfile.fromJson(
          await desk.api.get('/v1/bookings/${booking.id}/training-profile'),
        );
      } on Object {
        return const TrainingProfile();
      }
    }

    Future<Balance?> balance() async {
      try {
        return await clientBalance(desk.api, booking);
      } on Object {
        return null;
      }
    }

    final (limits, left) = await (profile(), balance()).wait;
    return LogStart(
      log: draft?.log ?? SessionLog.fromJson(json),
      source: json['source'] as String? ?? 'empty',
      askLimits: json['ask_limits'] as bool? ?? false,
      lastLoads: [
        for (final row in rowsOf(json, 'last_loads'))
          LastLoad(
            name: row['name'] as String? ?? '',
            load: '${row['load'] ?? ''}',
            reps: row['reps'] as int? ?? 0,
          ),
      ],
      profile: limits,
      balance: left,
      draft: draft,
    );
  }

  @override
  Widget build(BuildContext context) => Loader(
    load: _load,
    builder: (context, start, reload) => SessionLogView(
      desk: desk,
      booking: booking,
      start: start,
      drafts: _drafts,
    ),
  );
}

class SessionLogView extends StatefulWidget {
  const SessionLogView({
    required this.desk,
    required this.booking,
    required this.start,
    required this.drafts,
    super.key,
  });

  final Desk desk;
  final Booking booking;
  final LogStart start;
  final LogDrafts drafts;

  @override
  State<SessionLogView> createState() => _SessionLogViewState();
}

class _SessionLogViewState extends State<SessionLogView> with Acting {
  late SessionLog _log = widget.start.log;
  late final _note = TextEditingController(text: _log.note);
  late bool _waiting = widget.start.draft?.waiting ?? false;
  Future<void> _writing = Future.value();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// Every change goes to the phone at once, one after the other.
  Future<void> _keep({bool waiting = false}) {
    final draft = LogDraft(
      log: _log,
      savedAt: widget.desk.now(),
      waiting: waiting,
    );
    return _writing = _writing.then(
      (_) => widget.drafts.write(widget.booking.id, draft),
    );
  }

  void _set(List<LogExercise> exercises) {
    setState(() {
      _log = SessionLog(
        note: _log.note,
        updatedAt: _log.updatedAt,
        exercises: exercises,
      );
    });
    _keep();
  }

  Future<void> _edit(int? index) async {
    final rows = _log.exercises;
    LogExercise? exercise = index == null ? null : rows[index];
    if (exercise == null) {
      final name = await open<String>(
        context,
        PickExercisePage(
          desk: widget.desk,
          known: [for (final row in widget.start.lastLoads) row.name],
        ),
      );
      if (name == null || !mounted) return;
      final last = widget.start.lastOf(name);
      exercise = LogExercise(
        name: name,
        sets: [
          for (var i = 0; i < 3; i++)
            LogSet(
              reps: (last?.reps ?? 0) == 0 ? 8 : last!.reps,
              load: last?.load ?? '0',
            ),
        ],
      );
    }
    final last = widget.start.lastOf(exercise.name);
    final change = await open<ExerciseChange>(
      context,
      EditExercisePage(
        clientName: widget.booking.clientName,
        exercise: exercise,
        last: last == null
            ? ''
            : context.l10n.lastTime(context.dates.number(last.load), last.reps),
        isNew: index == null,
        canMoveUp: index != null && index > 0,
      ),
    );
    if (change == null || !mounted) return;
    final next = [...rows];
    switch (change) {
      case SaveExercise(:final exercise):
        index == null ? next.add(exercise) : next[index] = exercise;
      case RemoveExercise():
        if (index != null) next.removeAt(index);
      case MoveExerciseUp(:final exercise):
        if (index != null && index > 0) {
          next
            ..removeAt(index)
            ..insert(index - 1, exercise);
        }
    }
    _set(next);
  }

  Future<void> _finish() async {
    if (_log.isEmpty) return refuse(context.l10n.logIsEmpty);
    Object? failed;
    await act(() async {
      await _keep(waiting: true);
      try {
        await sendLog(widget.desk.api, widget.booking.id, _log);
        await widget.drafts.remove(widget.booking.id);
      } on Object catch (err) {
        failed = err;
      }
    });
    if (!mounted) return;
    final err = failed;
    if (err == null) {
      widget.desk.changes.ring();
      say(context, context.l10n.logSaved);
      Navigator.pop(context, true);
      return;
    }
    final api = err is AuthException ? err : null;
    if (api?.code == 'log_changed' || api?.code == 'log_exists') {
      return _choose();
    }
    final offline = api == null || api.status == null || api.status! >= 500;
    // A refused log is not sent again by itself. The trainer fixes it.
    if (!offline) await _keep();
    if (!mounted) return;
    setState(() {
      _waiting = offline;
      error = offline ? null : errorText(context.l10n, err);
    });
  }

  /// Another phone saved this log too. The trainer picks one.
  Future<void> _choose() async {
    final here = _log;
    final SessionLog online;
    try {
      online = SessionLog.fromJson(
        await widget.desk.api.get('/v1/bookings/${widget.booking.id}/log'),
      );
    } on Object catch (err) {
      if (mounted) refuse(errorText(context.l10n, err));
      return;
    }
    if (!mounted) return;
    final keep = await open<bool>(
      context,
      LogChangedPage(
        booking: widget.booking,
        here: widget.desk.now(),
        online: instant(online.updatedAt),
      ),
    );
    if (keep == null || !mounted) return;
    if (keep) {
      setState(() {
        _log = SessionLog(
          note: here.note,
          exercises: here.exercises,
          updatedAt: online.updatedAt,
        );
      });
      return _finish();
    }
    await widget.drafts.remove(widget.booking.id);
    widget.desk.changes.ring();
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final start = widget.start;
    final booking = widget.booking;
    final balance = start.balance;
    final saved = _log.updatedAt.isNotEmpty;
    final empty = _log.exercises.isEmpty;
    return PageFrame(
      eyebrow: '${dates.day(booking.startsAt)} ${booking.time}',
      title: booking.clientName,
      lead: saved
          ? l10n.logEditLead
          : start.source == 'last_session'
          ? l10n.logCopied
          : empty
          ? l10n.noLogToCopy
          : '',
      error: error,
      actions: [
        if (empty)
          PrimaryButton(
            label: l10n.addFirstExercise,
            onPressed: busy ? null : () => _edit(null),
          )
        else
          PrimaryButton(
            label: _waiting
                ? l10n.tryAgain
                : saved
                ? l10n.saveLog
                : l10n.finishSession,
            onPressed: busy ? null : _finish,
          ),
        if (!empty)
          TextLink(
            label: l10n.addExercise,
            onPressed: busy ? null : () => _edit(null),
          )
        else if (_log.note.trim().isNotEmpty)
          CardButton(
            label: l10n.finishSession,
            onPressed: busy ? null : _finish,
          ),
      ],
      children: [
        if (_waiting)
          LinkRow(
            icon: Icons.cloud_off_outlined,
            title: l10n.savedNotSent,
            sub: l10n.sendsLater,
          ),
        if (start.profile.limits.isNotEmpty)
          ValueRow(
            label: start.askLimits
                ? l10n.limitsAskAgain
                : start.profile.checkedOn.isEmpty
                ? l10n.limits
                : l10n.limitsChecked(dates.dayOf(start.profile.checkedOn)),
            value: start.profile.limits,
          )
        else if (start.askLimits)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.askAboutPain(firstName(booking.clientName)),
              style: rowQuiet,
            ),
          ),
        for (final (index, row) in _log.exercises.indexed)
          RecordRow(
            isHour: false,
            lead: '${dates.number(row.load)} kg',
            title: row.name,
            sub: [
              setsText(context, row),
              if (start.lastOf(row.name) case final last?)
                l10n.lastLoad(dates.number(last.load)),
            ].join(', '),
            onTap: busy ? null : () => _edit(index),
          ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.logNote,
          hint: l10n.logNoteHint,
          controller: _note,
          maxLines: 5,
          maxLength: 2000,
          onChanged: (text) {
            _log = SessionLog(
              note: text,
              updatedAt: _log.updatedAt,
              exercises: _log.exercises,
            );
            _keep();
            if (empty) setState(() {});
          },
        ),
        if (balance != null &&
            balance.started &&
            booking.status == SessionStatus.confirmed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.balanceGoes(balance.left, balance.left - 1),
              style: rowQuiet,
            ),
          ),
      ],
    );
  }
}

/// Two versions of one log. Pops true for this phone's.
class LogChangedPage extends StatelessWidget {
  const LogChangedPage({
    required this.booking,
    required this.here,
    required this.online,
    super.key,
  });

  final Booking booking;
  final DateTime here;
  final DateTime online;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    return PageFrame(
      eyebrow: '${dates.day(booking.startsAt)} ${booking.time}',
      title: l10n.whichLog,
      lead: l10n.whichLogLead,
      actions: [
        PrimaryButton(
          label: l10n.keepThisPhone,
          onPressed: () => Navigator.pop(context, true),
        ),
        CardButton(
          label: l10n.useOnline,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
      children: [
        ValueRow(label: l10n.thisPhone, value: dates.moment(here)),
        ValueRow(label: l10n.savedOnline, value: dates.moment(online)),
      ],
    );
  }
}

/// A trainer's name for a movement the library does not have.
class PickExercisePage extends StatefulWidget {
  const PickExercisePage({
    required this.desk,
    this.known = const [],
    super.key,
  });

  final Desk desk;

  /// What this client did before.
  final List<String> known;

  @override
  State<PickExercisePage> createState() => _PickExercisePageState();
}

class _PickExercisePageState extends State<PickExercisePage> with Acting {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final typed = _name.text.trim();
    return Quiet(
      load: () => widget.desk.api.get('/v1/exercises'),
      builder: (context, json) {
        final names = <String>[...widget.known];
        for (final row in rowsOf(json ?? const {}, 'exercises')) {
          final name = '${row['name'] ?? ''}';
          final title = name.isEmpty
              ? name
              : name[0].toUpperCase() + name.substring(1);
          if (!names.any((old) => old.toLowerCase() == name.toLowerCase())) {
            names.add(title);
          }
        }
        final shown = [
          for (final name in names)
            if (name.toLowerCase().contains(typed.toLowerCase())) name,
        ];
        return PageFrame(
          title: l10n.addExercise,
          lead: l10n.pickExerciseLead,
          actions: [
            if (typed.isNotEmpty)
              PrimaryButton(
                label: l10n.useName(typed),
                onPressed: () => Navigator.pop(context, typed),
              ),
          ],
          children: [
            AppTextField(
              label: l10n.exerciseName,
              hint: 'Back squat',
              controller: _name,
              maxLength: 80,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            for (final name in shown)
              LinkRow(
                title: name,
                trailing: widget.known.contains(name)
                    ? RowNote(l10n.doneBefore, color: AppColors.muted)
                    : null,
                onTap: () => Navigator.pop(context, name),
              ),
          ],
        );
      },
    );
  }
}
