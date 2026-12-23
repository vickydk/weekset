import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../domain/booking.dart';
import '../domain/hours.dart';
import 'request_hour.dart';

/// A date of a fixed week that could not be booked.
class LeftOut {
  const LeftOut({required this.startsAt, required this.booked});

  final DateTime startsAt;

  /// Somebody has it. Otherwise the trainer is not open then.
  final bool booked;
}

/// The same hour on one or more weekdays, for eight weeks.
class FixedWeekPage extends StatefulWidget {
  const FixedWeekPage({
    required this.desk,
    required this.hours,
    required this.start,
    super.key,
  });

  final Desk desk;
  final List<OpenHour> hours;
  final OpenHour start;

  @override
  State<FixedWeekPage> createState() => _FixedWeekPageState();
}

class _FixedWeekPageState extends State<FixedWeekPage> with Acting {
  late String _time = widget.start.time;
  late final Set<int> _days = {widget.start.startsAt.weekday};
  int _sent = 0;
  List<LeftOut>? _left;

  /// The next open date of each weekday at [_time].
  Map<int, OpenHour> get _byDay {
    final out = <int, OpenHour>{};
    for (final hour in widget.hours) {
      if (hour.time == _time) {
        out.putIfAbsent(hour.startsAt.weekday, () => hour);
      }
    }
    return out;
  }

  Future<void> _send() async {
    final hours = _byDay;
    final days = (_days.toList()..sort());
    var sent = 0;
    final left = <LeftOut>[];
    final done = await act(() async {
      for (final day in days) {
        final hour = hours[day];
        if (hour == null) continue;
        try {
          final json = await widget.desk.api.post(
            '/v1/booking-series',
            hour.body,
          );
          sent += json['booked'] as int? ?? 0;
          for (final row in rowsOf(json, 'conflicts')) {
            left.add(
              LeftOut(
                startsAt: instant(row['starts_at']),
                booked: row['reason'] == 'already_booked',
              ),
            );
          }
        } on Object catch (err) {
          if (!isNoFreeDates(err)) {
            // Earlier weekdays are saved, so they are shown, not sent twice.
            if (sent == 0) rethrow;
            break;
          }
        }
      }
    });
    widget.desk.changes.ring();
    if (!done || !mounted) return;
    left.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    setState(() {
      _sent = sent;
      _left = left;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final left = _left;
    if (left != null) {
      return FixedWeekResult(
        sent: _sent,
        left: left,
        onPick: (row) => open<void>(
          context,
          PickHourPage(desk: widget.desk, day: row.startsAt),
        ),
        onDone: () => Navigator.pop(context),
        onAgain: () => setState(() => _left = null),
      );
    }
    final hours = _byDay;
    final times = {for (final hour in widget.hours) hour.time}.toList()..sort();
    final days = _days.toList()..sort();
    return PageFrame(
      eyebrow: l10n.fixedWeek,
      title: days.isEmpty
          ? l10n.pickDays
          : [for (final day in days) dates.shortWeekday(day)].join(', '),
      lead: l10n.fixedWeekLead(_time),
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.sendRequest,
          onPressed: busy || days.isEmpty ? null : _send,
        ),
      ],
      children: [
        SectionLabel(l10n.days),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [
            for (var day = 1; day <= 7; day++)
              ChoicePill(
                label: dates.shortWeekday(day),
                selected: _days.contains(day),
                onTap: hours.containsKey(day)
                    ? () => setState(
                        () => _days.contains(day)
                            ? _days.remove(day)
                            : _days.add(day),
                      )
                    : null,
              ),
          ],
        ),
        SectionLabel(l10n.time),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [
            for (final time in times)
              ChoicePill(
                label: time,
                selected: time == _time,
                onTap: () => setState(() {
                  _time = time;
                  _days.removeWhere((day) => !_byDay.containsKey(day));
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.fixedWeekHint, style: rowQuiet),
      ],
    );
  }
}

/// What was saved, and every date that was not.
class FixedWeekResult extends StatelessWidget {
  const FixedWeekResult({
    required this.sent,
    required this.left,
    required this.onPick,
    required this.onDone,
    required this.onAgain,
    super.key,
  });

  final int sent;
  final List<LeftOut> left;
  final ValueChanged<LeftOut> onPick;
  final VoidCallback onDone;
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (sent == 0) {
      return PageFrame(
        eyebrow: l10n.fixedWeek,
        title: l10n.noDatesSaved,
        lead: l10n.noDatesSavedLead,
        actions: [
          PrimaryButton(label: l10n.pickAnotherTime, onPressed: onAgain),
          TextLink(label: l10n.backToSchedule, onPressed: onDone),
        ],
      );
    }
    return PageFrame(
      eyebrow: l10n.fixedWeek,
      title: l10n.datesSent(sent),
      lead: left.isEmpty
          ? l10n.fixedWeekAllSent
          : l10n.datesLeftOut(left.length),
      actions: [PrimaryButton(label: l10n.done, onPressed: onDone)],
      children: [
        for (final row in left)
          RecordRow(
            lead: hourOf(row.startsAt),
            title: context.dates.day(row.startsAt),
            sub: row.booked ? l10n.alreadyBooked : l10n.notOpen,
            trailing: RowNote(l10n.notSaved, color: AppColors.clay),
            onTap: () => onPick(row),
          ),
      ],
    );
  }
}

/// One choice in a small group. A choice that is not possible is dim.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: onTap != null,
      child: Material(
        color: selected ? AppColors.lime : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: selected ? AppColors.lime : AppColors.line),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: selected
                    ? AppColors.charcoal
                    : onTap == null
                    ? AppColors.line
                    : AppColors.paper,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
