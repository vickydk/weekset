import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/status_chip.dart';
import '../booking_row.dart';
import '../domain/booking.dart';
import 'trainer_session.dart';

/// Every session of the trainer's week, Monday to Sunday.
class TrainerWeekPage extends StatefulWidget {
  const TrainerWeekPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<TrainerWeekPage> createState() => _TrainerWeekPageState();
}

class _TrainerWeekPageState extends State<TrainerWeekPage> {
  int _week = 0;

  DateTime get _monday {
    final now = widget.desk.now();
    return DateTime(now.year, now.month, now.day - now.weekday + 1 + _week * 7);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final monday = _monday;
    final end = DateTime(monday.year, monday.month, monday.day + 7);
    return Loader(
      key: ValueKey(_week),
      listen: widget.desk.changes,
      load: () => loadBookings(widget.desk.api, monday, end),
      builder: (context, bookings, reload) {
        // A cancelled or declined hour is open again.
        final shown = [
          for (final booking in bookings)
            if (booking.status != SessionStatus.cancelled &&
                booking.status != SessionStatus.declined)
              booking,
        ];
        return PageFrame(
          eyebrow: _week == 0 ? l10n.thisWeek : context.dates.weekOf(monday),
          title: l10n.bookedSessions,
          lead: shown.isEmpty ? l10n.noSessionsWeek : '',
          onRefresh: reload,
          actions: [
            WeekStepper(onStep: (step) => setState(() => _week += step)),
          ],
          children: [
            for (final booking in shown)
              BookingRow(
                booking: booking,
                title: booking.clientName,
                onTap: () => open<void>(
                  context,
                  TrainerSessionPage(desk: widget.desk, booking: booking),
                ),
              ),
          ],
        );
      },
    );
  }
}

class WeekStepper extends StatelessWidget {
  const WeekStepper({required this.onStep, super.key});

  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      children: [
        TextButton(onPressed: () => onStep(-1), child: Text(l10n.previousWeek)),
        TextButton(onPressed: () => onStep(1), child: Text(l10n.nextWeek)),
      ],
    );
  }
}
