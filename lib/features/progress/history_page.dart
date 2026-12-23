import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../schedule/booking_row.dart';
import '../schedule/client/fixed_week.dart';
import '../schedule/domain/booking.dart';
import '../schedule/domain/log.dart';
import 'progress.dart';
import 'progress_pages.dart';

/// One page of finished sessions. An empty [nextBefore] is the last page.
class HistoryPage {
  const HistoryPage({required this.bookings, required this.nextBefore});

  final List<Booking> bookings;
  final String nextBefore;

  factory HistoryPage.fromJson(Map<String, dynamic> json) => HistoryPage(
    bookings: [
      for (final row in rowsOf(json, 'bookings')) Booking.fromJson(row),
    ],
    nextBefore: json['next_before'] as String? ?? '',
  );
}

Future<HistoryPage> loadHistory(
  Backend api, {
  String clientId = '',
  String before = '',
}) async {
  final query = Uri(
    queryParameters: {
      'limit': '20',
      if (clientId.isNotEmpty) 'client_id': clientId,
      if (before.isNotEmpty) 'before': before,
    },
  ).query;
  return HistoryPage.fromJson(await api.get('/v1/history?$query'));
}

/// The client's History tab: sessions, and the same work by exercise.
class HistoryTab extends StatefulWidget {
  const HistoryTab({required this.desk, super.key});

  final Desk desk;

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> with Acting {
  bool _byExercise = false;
  final _older = <Booking>[];
  String? _before;

  Future<(HistoryPage, List<ExerciseProgress>)> _load() async {
    final page = loadHistory(widget.desk.api);
    final progress = loadProgress(widget.desk.api, null);
    final out = (await page, await progress);
    _older.clear();
    _before = out.$1.nextBefore;
    return out;
  }

  Future<void> _more() => act(() async {
    final page = await loadHistory(widget.desk.api, before: _before ?? '');
    _older.addAll(page.bookings);
    _before = page.nextBefore;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader(
      tab: true,
      load: _load,
      listen: widget.desk.changes,
      builder: (context, data, reload) {
        final sessions = [...data.$1.bookings, ..._older];
        if (sessions.isEmpty && data.$2.isEmpty) {
          return PageFrame(
            tab: true,
            title: l10n.history,
            lead: l10n.historyEmpty,
            onRefresh: reload,
          );
        }
        return PageFrame(
          tab: true,
          title: l10n.history,
          onRefresh: reload,
          children: [
            Wrap(
              spacing: 6,
              children: [
                for (final (label, exercise) in [
                  (l10n.sessions, false),
                  (l10n.exercises, true),
                ])
                  ChoicePill(
                    label: label,
                    selected: _byExercise == exercise,
                    onTap: () => setState(() => _byExercise = exercise),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_byExercise)
              ExerciseList(
                exercises: data.$2,
                onOpen: (row) => open<void>(
                  context,
                  TrendPage(desk: widget.desk, exercise: row),
                ),
              )
            else ...[
              if (sessions.isEmpty) Text(l10n.historyEmpty, style: rowQuiet),
              for (final booking in sessions)
                BookingRow(
                  booking: booking,
                  title: context.dates.day(booking.startsAt),
                  sub: booking.trainerName,
                  onTap: () => open<void>(
                    context,
                    ReadSessionPage(desk: widget.desk, booking: booking),
                  ),
                ),
              if (error != null) Text(error!, style: rowQuiet),
              if ((_before ?? '').isNotEmpty)
                TextLink(
                  label: l10n.olderSessions,
                  onPressed: busy ? null : _more,
                ),
            ],
          ],
        );
      },
    );
  }
}

/// A finished session. Only the trainer can edit it.
class ReadSessionPage extends StatelessWidget {
  const ReadSessionPage({required this.desk, required this.booking, super.key});

  final Desk desk;
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Loader(
      load: () async => SessionLog.fromJson(
        await desk.api.get('/v1/bookings/${booking.id}/log'),
      ),
      builder: (context, log, reload) =>
          ReadSessionView(booking: booking, log: log),
    );
  }
}

class ReadSessionView extends StatelessWidget {
  const ReadSessionView({required this.booking, required this.log, super.key});

  final Booking booking;
  final SessionLog log;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final edited = DateTime.tryParse(log.updatedAt)?.toLocal();
    return PageFrame(
      eyebrow: dates.moment(booking.startsAt),
      title: log.exercises.isEmpty
          ? l10n.session
          : l10n.exercisesCount(log.exercises.length),
      lead: log.note,
      children: [
        for (final exercise in log.exercises)
          RecordRow(
            isHour: false,
            lead: '${dates.number(exercise.load)} kg',
            title: exercise.name,
            sub: setsText(context, exercise),
          ),
        const SizedBox(height: 8),
        Text(
          edited == null
              ? l10n.writtenBy(booking.trainerName)
              : l10n.writtenByAt(booking.trainerName, dates.moment(edited)),
          style: rowQuiet,
        ),
      ],
    );
  }
}

/// "3 sets of 6" when every set is the same, or each set on its own.
String setsText(BuildContext context, LogExercise exercise) {
  final sets = exercise.sets;
  if (sets.isEmpty) return '';
  final same = sets.every(
    (set) => set.reps == sets.first.reps && set.load == sets.first.load,
  );
  if (same) return context.l10n.setsOf(sets.length, sets.first.reps);
  return [
    for (final set in sets)
      '${set.reps} × ${context.dates.number(set.load)} kg',
  ].join(', ');
}
