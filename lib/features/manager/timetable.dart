import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_chip.dart';
import '../profile/settings_pages.dart';
import '../schedule/booking_row.dart';
import '../schedule/domain/booking.dart';

/// Who trains when. Notes stay with the trainer.
class TimetableTab extends StatefulWidget {
  const TimetableTab({required this.desk, this.tab = true, super.key});

  final Desk desk;
  final bool tab;

  @override
  State<TimetableTab> createState() => _TimetableTabState();
}

class _TimetableTabState extends State<TimetableTab> {
  int _day = 0;

  Future<List<Booking>> _load() async {
    final now = widget.desk.now();
    final from = DateTime(now.year, now.month, now.day);
    final to = DateTime(now.year, now.month, now.day + 7);
    final json = await widget.desk.api.get(
      '/v1/timetable?from=${stamp(from)}&to=${stamp(to)}',
    );
    return [for (final row in rowsOf(json, 'sessions')) Booking.fromJson(row)]
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
  }

  @override
  Widget build(BuildContext context) => Loader(
    tab: widget.tab,
    listen: widget.desk.changes,
    load: _load,
    builder: (context, sessions, reload) {
      final now = widget.desk.now();
      final days = daysFrom(now, 7);
      final shown = [
        for (final row in sessions)
          if (sameDay(row.startsAt, days[_day])) row,
      ];
      return PageFrame(
        tab: widget.tab,
        eyebrow: widget.desk.place,
        title: 'Schedule',
        lead: 'Who trains when. Notes stay with the trainer.',
        onRefresh: reload,
        children: [
          DayStrip(
            days: days,
            selected: _day,
            isEmpty: (day) =>
                !sessions.any((row) => sameDay(row.startsAt, day)),
            onSelected: (next) => setState(() => _day = next),
          ),
          const SizedBox(height: 16),
          if (shown.isEmpty)
            const Text('No sessions this day.', style: rowQuiet),
          for (final booking in shown)
            BookingRow(
              booking: booking,
              title: booking.trainerName,
              sub: booking.cover
                  ? '${booking.clientName}, for ${firstName(booking.coverFor)}'
                  : booking.clientName,
              onTap:
                  booking.status == SessionStatus.confirmed &&
                      !booking.hasStarted(now)
                  ? () => open<void>(
                      context,
                      ChangeTrainerPage(desk: widget.desk, booking: booking),
                    )
                  : null,
            ),
        ],
      );
    },
  );
}

/// Another trainer takes one session.
class ChangeTrainerPage extends StatelessWidget {
  const ChangeTrainerPage({
    required this.desk,
    required this.booking,
    super.key,
  });

  final Desk desk;
  final Booking booking;

  @override
  Widget build(BuildContext context) => Loader(
    load: () async => [
      for (final row in rowsOf(
        await desk.api.get('/v1/bookings/${booking.id}/free-trainers'),
        'trainers',
      ))
        (row['user_id'] as String? ?? '', row['display_name'] as String? ?? ''),
    ],
    builder: (context, trainers, reload) => ChangeTrainerView(
      place: desk.place,
      booking: booking,
      trainers: trainers,
      onGive: (id) async {
        await desk.api.post('/v1/bookings/${booking.id}/substitute', {
          'trainer_user_id': id,
        });
        desk.changes.ring();
      },
      onRefused: reload,
    ),
  );
}

class ChangeTrainerView extends StatefulWidget {
  const ChangeTrainerView({
    required this.place,
    required this.booking,
    required this.trainers,
    required this.onGive,
    this.onRefused,
    super.key,
  });

  final String place;
  final Booking booking;
  final List<(String id, String name)> trainers;
  final Future<void> Function(String id) onGive;
  final VoidCallback? onRefused;

  @override
  State<ChangeTrainerView> createState() => _ChangeTrainerViewState();
}

class _ChangeTrainerViewState extends State<ChangeTrainerView> with Acting {
  String? _picked;

  Future<void> _give(String id) async {
    final done = await act(() => widget.onGive(id));
    if (!mounted) return;
    done ? Navigator.pop(context) : widget.onRefused?.call();
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final picked = widget.trainers
        .where((row) => row.$1 == _picked)
        .firstOrNull;
    return PageFrame(
      eyebrow: widget.place,
      title:
          '${booking.clientName}, '
          '${context.dates.shortWeekday(booking.startsAt.weekday)} '
          '${booking.time}',
      lead: widget.trainers.isEmpty
          ? 'No other trainer is free at that time.'
          : 'Only trainers who are free at that time. The client gets a '
                'notice and can cancel without using a session.',
      error: error,
      actions: [
        if (widget.trainers.isNotEmpty)
          PrimaryButton(
            label: picked == null ? 'Choose a trainer' : 'Give to ${picked.$2}',
            onPressed: busy || picked == null ? null : () => _give(picked.$1),
          ),
      ],
      children: [
        for (final (id, name) in widget.trainers)
          ChoiceRow(
            title: name,
            sub: 'Free at ${booking.time}',
            selected: id == _picked,
            onTap: () => setState(() => _picked = id),
          ),
      ],
    );
  }
}
