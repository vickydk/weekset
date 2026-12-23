import 'package:flutter/material.dart';

import '../../core/format/dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../../core/widgets/status_chip.dart';
import 'client_week.dart';
import 'trainer_session_actions.dart';

/// One saved weekly window.
class TemplateWindow {
  const TemplateWindow({
    required this.weekday,
    required this.localStart,
    required this.localEnd,
  });

  final int weekday;
  final String localStart;
  final String localEnd;

  factory TemplateWindow.fromJson(Map<String, dynamic> json) {
    return TemplateWindow(
      weekday: json['weekday'] as int? ?? 0,
      localStart: json['local_start'] as String? ?? '',
      localEnd: json['local_end'] as String? ?? '',
    );
  }
}

/// One concrete hour on the trainer's week.
class HourSlot {
  const HourSlot({
    required this.time,
    required this.open,
    this.id,
    this.startsAt,
    this.endsAt,
  });

  final String time;
  final bool open;
  final String? id;
  final String? startsAt;
  final String? endsAt;

  String get day => dayLabelOf(startsAt);
}

/// Open windows plus the template the trainer edits.
class AvailabilityPage {
  const AvailabilityPage({required this.hours, required this.template});

  final List<HourSlot> hours;
  final List<TemplateWindow> template;

  factory AvailabilityPage.fromJson(Map<String, dynamic> json) {
    final hours = <HourSlot>[];
    for (final raw in json['windows'] as List<dynamic>? ?? []) {
      final row = raw as Map<String, dynamic>;
      hours.add(
        HourSlot(
          time: _hour(row['starts_at'] as String? ?? ''),
          open: true,
          startsAt: row['starts_at'] as String?,
          endsAt: row['ends_at'] as String?,
        ),
      );
    }
    for (final raw in json['closed'] as List<dynamic>? ?? []) {
      final row = raw as Map<String, dynamic>;
      hours.add(
        HourSlot(
          time: _hour(row['starts_at'] as String? ?? ''),
          open: false,
          id: row['id'] as String?,
          startsAt: row['starts_at'] as String?,
          endsAt: row['ends_at'] as String?,
        ),
      );
    }
    // The API sends every instant in UTC, so the text sorts by date and hour.
    hours.sort((a, b) => (a.startsAt ?? '').compareTo(b.startsAt ?? ''));
    final template = <TemplateWindow>[
      for (final raw in json['template'] as List<dynamic>? ?? [])
        TemplateWindow.fromJson(raw as Map<String, dynamic>),
    ];
    return AvailabilityPage(hours: hours, template: template);
  }
}

String _hour(String iso) {
  if (iso.length < 16) return iso;
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso.substring(11, 16);
  final local = parsed.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// The PT's next two weeks: booked sessions between the open and closed hours,
/// under one heading for each day.
class AvailabilityWeek extends StatelessWidget {
  const AvailabilityWeek({
    required this.hours,
    this.sessions = const [],
    this.onAdd,
    this.onToggle,
    this.onAction,
    super.key,
  });

  final List<HourSlot> hours;
  final List<WeekBooking> sessions;
  final VoidCallback? onAdd;
  final ValueChanged<HourSlot>? onToggle;
  final void Function(WeekBooking session, SessionAction action)? onAction;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (final hour in hours) (at: hour.startsAt ?? '', row: _hour(hour)),
      for (final session in sessions)
        if (_belongs(session)) (at: session.startsAt, row: _session(session)),
    ];
    if (rows.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EmptyState(
            title: 'No hours yet',
            message:
                'Add the hours you can train. An empty week stays unpublished.',
          ),
          if (onAdd != null) ...[
            const SizedBox(height: 16),
            PrimaryButton(label: 'Add hours', onPressed: onAdd),
          ],
        ],
      );
    }
    // The API sends every instant in UTC, so the text sorts by date and hour.
    rows.sort((a, b) => a.at.compareTo(b.at));
    final today = dayLabel(DateTime.now());
    final children = <Widget>[];
    var day = '';
    for (final entry in rows) {
      final next = dayLabelOf(entry.at);
      if (next != day) {
        day = next;
        children.add(_heading(day == today ? 'Today, $day' : day));
      }
      children.add(entry.row);
    }
    return ListView(
      children: [
        ...children,
        if (onAdd != null) ...[
          const SizedBox(height: 16),
          SecondaryButton(label: 'Add hours', onPressed: onAdd),
        ],
      ],
    );
  }

  /// A cancelled or declined hour is open again, so it is listed as open.
  bool _belongs(WeekBooking session) =>
      session.status != SessionStatus.cancelled &&
      session.status != SessionStatus.declined;

  Widget _heading(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.paper,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _session(WeekBooking session) {
    return _card(
      time: session.time,
      label: session.clientName.isEmpty ? session.title : session.clientName,
      labelColor: AppColors.paper,
      trailing: StatusChip(status: session.status),
      actions: [
        if (onAction != null)
          for (final action in actionsFor(
            status: session.status,
            startsAt: session.startsAt,
            counts: session.counts,
          ))
            TextButton(
              onPressed: () => onAction!(session, action),
              child: Text(action.label),
            ),
      ],
    );
  }

  Widget _hour(HourSlot hour) {
    return _card(
      time: hour.time,
      label: hour.open ? 'Open' : 'Closed',
      labelColor: AppColors.muted,
      trailing: onToggle == null
          ? null
          : TextButton(
              onPressed: () => onToggle!(hour),
              child: Text(hour.open ? 'Close' : 'Open again'),
            ),
    );
  }

  Widget _card({
    required String time,
    required String label,
    required Color labelColor,
    Widget? trailing,
    List<Widget> actions = const [],
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: AppColors.paper,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(label, style: TextStyle(color: labelColor, fontSize: 16)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
          if (actions.isNotEmpty) Wrap(children: actions),
        ],
      ),
    );
  }
}
