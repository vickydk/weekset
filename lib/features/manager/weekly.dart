import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/status_chip.dart';
import '../schedule/domain/booking.dart';
import '../schedule/trainer/trainer_week.dart';
import 'people.dart';

/// How the sessions of one week ended.
class WeekTotals {
  const WeekTotals({
    this.completed = 0,
    this.cancelled = 0,
    this.lateCancelled = 0,
    this.noShow = 0,
  });

  final int completed;
  final int cancelled;
  final int lateCancelled;
  final int noShow;

  bool get isEmpty => completed + cancelled + lateCancelled + noShow == 0;

  int of(SessionStatus status) => switch (status) {
    SessionStatus.completed => completed,
    SessionStatus.cancelled => cancelled,
    SessionStatus.lateCancelled => lateCancelled,
    SessionStatus.noShow => noShow,
    _ => 0,
  };

  factory WeekTotals.fromJson(Object? raw) {
    final json = raw as Map<String, dynamic>? ?? const {};
    return WeekTotals(
      completed: json['completed'] as int? ?? 0,
      cancelled: json['cancelled'] as int? ?? 0,
      lateCancelled: json['late_cancelled'] as int? ?? 0,
      noShow: json['no_show'] as int? ?? 0,
    );
  }
}

/// Somebody without a session in the last 14 days and the next 14.
class QuietClient {
  const QuietClient({
    required this.id,
    required this.name,
    this.trainerName = '',
    this.lastAt,
  });

  final String id;
  final String name;
  final String trainerName;
  final DateTime? lastAt;
}

/// One week of a branch or a center. It holds counts, names and hours, and
/// nothing about the training itself.
class WeekReport {
  const WeekReport({
    this.totals = const WeekTotals(),
    this.previous = const WeekTotals(),
    this.trainers = const [],
    this.sessions = const [],
    this.quiet = const [],
  });

  final WeekTotals totals;
  final WeekTotals previous;
  final List<(String name, WeekTotals totals)> trainers;
  final List<Booking> sessions;
  final List<QuietClient> quiet;

  factory WeekReport.fromJson(Map<String, dynamic> json) => WeekReport(
    totals: WeekTotals.fromJson(json['totals']),
    previous: WeekTotals.fromJson(json['previous']),
    trainers: [
      for (final row in rowsOf(json, 'trainers'))
        (row['name'] as String? ?? '', WeekTotals.fromJson(row['totals'])),
    ],
    sessions: [
      for (final row in rowsOf(json, 'sessions')) Booking.fromJson(row),
    ],
    quiet: [
      for (final row in rowsOf(json, 'clients_to_contact'))
        QuietClient(
          id: row['user_id'] as String? ?? '',
          name: row['name'] as String? ?? '',
          trainerName: row['trainer_name'] as String? ?? '',
          lastAt: DateTime.tryParse(row['last_session_at'] as String? ?? '')
              ?.toLocal(),
        ),
    ],
  );
}

class WeeklyPage extends StatefulWidget {
  const WeeklyPage({required this.desk, this.branchId, super.key});

  final Desk desk;

  /// One branch of a center account.
  final String? branchId;

  @override
  State<WeeklyPage> createState() => _WeeklyPageState();
}

class _WeeklyPageState extends State<WeeklyPage> {
  int _back = 0;

  Desk get _desk => widget.desk;

  DateTime get _monday {
    final now = _desk.now();
    return DateTime(now.year, now.month, now.day - now.weekday + 1 - 7 * _back);
  }

  Future<(WeekReport, List<(String, String, WeekTotals)>)> _load() async {
    final path = '/v1/reports/weekly?week_start=${localDate(_monday)}';
    final branch = widget.branchId;
    final api = branch == null ? _desk.api : _desk.api.atBranch(branch);
    final all = api.get(path);
    final branches = isCenter(_desk) && branch == null
        ? await [
            for (final row in _desk.membership.branches)
              _desk.api.atBranch(row.id).get(path),
          ].wait
        : const <Map<String, dynamic>>[];
    return (
      WeekReport.fromJson(await all),
      [
        for (final (index, json) in branches.indexed)
          (
            _desk.membership.branches[index].id,
            _desk.membership.branches[index].name,
            WeekReport.fromJson(json).totals,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Loader(
    key: ValueKey(_back),
    load: _load,
    builder: (context, data, reload) {
      var place = _desk.place;
      if (isCenter(_desk)) {
        place = _desk.centerName;
        for (final row in _desk.membership.branches) {
          if (row.id == widget.branchId) place = '$place · ${row.name}';
        }
      }
      return WeeklyView(
        place: place,
        monday: _monday,
        isNow: _back == 0,
        allBranches: isCenter(_desk) && widget.branchId == null,
        report: data.$1,
        branches: data.$2,
        onRefresh: reload,
        onStep: (step) => setState(() => _back -= step),
        onBranch: (id) =>
            open<void>(context, WeeklyPage(desk: _desk, branchId: id)),
        onPerson: (id) =>
            open<void>(context, PersonPage(desk: _desk, personId: id)),
      );
    },
  );
}

class WeeklyView extends StatelessWidget {
  const WeeklyView({
    required this.place,
    required this.monday,
    required this.report,
    required this.onStep,
    this.isNow = true,
    this.allBranches = false,
    this.branches = const [],
    this.onBranch,
    this.onPerson,
    this.onRefresh,
    super.key,
  });

  final String place;
  final DateTime monday;
  final WeekReport report;
  final ValueChanged<int> onStep;
  final bool isNow;
  final bool allBranches;
  final List<(String id, String name, WeekTotals totals)> branches;
  final ValueChanged<String>? onBranch;
  final ValueChanged<String>? onPerson;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final range = context.dates.weekOf(monday);
    final none = report.totals.isEmpty;
    return PageFrame(
      eyebrow: place,
      title: isNow ? 'This week' : 'Week of ${context.dates.day(monday)}',
      lead: none
          ? 'No sessions ended this week.'
          : '${allBranches ? 'All branches' : 'Sessions'}, $range.',
      onRefresh: onRefresh,
      actions: [WeekStepper(onStep: onStep)],
      children: [
        if (!none || !report.previous.isEmpty)
          _Totals(
            report: report,
            onTap: (status) => open<void>(
              context,
              WeekSessionsPage(
                place: place,
                range: range,
                status: status,
                sessions: [
                  for (final row in report.sessions)
                    if (row.status == status) row,
                ],
              ),
            ),
          ),
        if (branches.isNotEmpty) const SectionLabel('Branches'),
        for (final (id, name, totals) in branches)
          LinkRow(
            title: name,
            sub: _completed(totals),
            onTap: () => onBranch?.call(id),
          ),
        if (report.trainers.isNotEmpty) const SectionLabel('Trainers'),
        for (final (name, totals) in report.trainers)
          LinkRow(title: name, sub: _completed(totals)),
        if (report.quiet.isNotEmpty) const SectionLabel('Clients to contact'),
        for (final client in report.quiet)
          LinkRow(
            title: client.name,
            sub: client.lastAt == null
                ? 'No session yet, none booked'
                : 'Last session ${context.dates.day(client.lastAt)}, '
                      'none booked',
            onTap: onPerson == null ? null : () => onPerson!(client.id),
          ),
      ],
    );
  }

  static String _completed(WeekTotals totals) => totals.isEmpty
      ? 'No sessions this week'
      : totals.completed == 1
      ? '1 session completed'
      : '${totals.completed} sessions completed';
}

/// Four counts, each beside last week. A count opens its sessions.
class _Totals extends StatelessWidget {
  const _Totals({required this.report, required this.onTap});

  final WeekReport report;
  final ValueChanged<SessionStatus> onTap;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final status in const [
        SessionStatus.completed,
        SessionStatus.cancelled,
        SessionStatus.lateCancelled,
        SessionStatus.noShow,
      ])
        _card(context, status),
    ];
    if (MediaQuery.textScalerOf(context).scale(10) > 13) {
      return Column(children: cards);
    }
    return Column(
      children: [
        for (var i = 0; i < 4; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: 8),
                Expanded(child: cards[i + 1]),
              ],
            ),
          ),
      ],
    );
  }

  Widget _card(BuildContext context, SessionStatus status) => CardSurface(
    onTap: () => onTap(status),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${report.totals.of(status)}',
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(statusWord(context.l10n, status), style: rowTitle),
        Text('last week ${report.previous.of(status)}', style: rowQuiet),
      ],
    ),
  );
}

/// The sessions behind one count.
class WeekSessionsPage extends StatelessWidget {
  const WeekSessionsPage({
    required this.place,
    required this.range,
    required this.status,
    required this.sessions,
    super.key,
  });

  final String place;
  final String range;
  final SessionStatus status;
  final List<Booking> sessions;

  @override
  Widget build(BuildContext context) => PageFrame(
    eyebrow: place,
    title: statusWord(context.l10n, status),
    lead:
        '${sessions.length} ${sessions.length == 1 ? 'session' : 'sessions'}, '
        '$range.',
    children: [
      for (final row in sessions)
        LinkRow(
          title: row.clientName,
          sub:
              '${context.dates.moment(row.startsAt)}, with '
              '${row.trainerName}',
        ),
    ],
  );
}
