import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/booking.dart';
import '../domain/hours.dart';
import 'session_page.dart';

/// Asks for another open hour. The old one stays until the trainer answers. It
/// is allowed until the start, and a late request says what a no means.
class MovePage extends StatelessWidget {
  const MovePage({required this.desk, required this.booking, super.key});

  final Desk desk;
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final now = desk.now();
    return Loader(
      load: () => loadHours(desk.api, now, now.add(const Duration(days: 14))),
      builder: (context, page, reload) => _PickMove(
        desk: desk,
        booking: booking,
        hours: page.open,
        reload: reload,
      ),
    );
  }
}

class _PickMove extends StatefulWidget {
  const _PickMove({
    required this.desk,
    required this.booking,
    required this.hours,
    required this.reload,
  });

  final Desk desk;
  final Booking booking;
  final List<OpenHour> hours;
  final Future<void> Function() reload;

  @override
  State<_PickMove> createState() => _PickMoveState();
}

class _PickMoveState extends State<_PickMove> with Acting {
  OpenHour? _picked;

  Future<void> _send(OpenHour hour) async {
    final done = await act(() async {
      final next = Booking.fromJson(
        await widget.desk.api.post(
          '/v1/bookings/${widget.booking.id}/move',
          hour.body,
        ),
      );
      final move = next.move;
      if (move != null) {
        await widget.desk.store.write(
          moveKey(next.id),
          move.expiresAt.toIso8601String(),
        );
      }
    });
    widget.desk.changes.ring();
    if (!mounted) return;
    if (done) return Navigator.pop(context);
    setState(() => _picked = null);
    await widget.reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final booking = widget.booking;
    final picked = _picked;
    final confirmed = booking.status == SessionStatus.confirmed;
    final late = booking.isLate(widget.desk.now());
    final trainer = firstName(booking.trainerName);
    return PageFrame(
      eyebrow: '${dates.day(booking.startsAt)} ${booking.time}',
      title: l10n.pickAnotherHour,
      lead: widget.hours.isEmpty
          ? l10n.noHoursPublished
          : confirmed
          ? late
                ? l10n.lateMoveLead(booking.cutoffHours, trainer)
                : l10n.moveLead(booking.time, trainer)
          : l10n.moveRequestLead,
      error: error,
      actions: [
        if (widget.hours.isNotEmpty)
          PrimaryButton(
            label: picked == null ? l10n.chooseHour : l10n.askFor(picked.time),
            onPressed: busy || picked == null ? null : () => _send(picked),
          ),
        TextLink(
          label: l10n.keepHour(booking.time),
          onPressed: () => Navigator.pop(context),
        ),
      ],
      children: [
        for (final hour in widget.hours)
          RecordRow(
            lead: hour.time,
            title: dates.day(hour.startsAt),
            sub: l10n.openHour,
            selected: identical(hour, picked),
            trailing: RowNote(
              identical(hour, picked) ? l10n.selected : l10n.open,
              color: AppColors.lime,
            ),
            onTap: () => setState(() => _picked = hour),
          ),
      ],
    );
  }
}
