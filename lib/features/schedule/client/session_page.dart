import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../reminders/reminders.dart';
import '../booking_row.dart';
import '../cancel_page.dart';
import '../domain/booking.dart';
import 'cover_page.dart';
import 'move_page.dart';

/// Remembers that this phone asked for a move, to say later that the trainer
/// never answered.
String moveKey(String bookingId) => 'seen.move.$bookingId';

/// One session of the client, and what they can still do with it.
class SessionPage extends StatefulWidget {
  const SessionPage({
    required this.desk,
    required this.booking,
    this.answer = ReminderAnswer.open,
    this.notice = '',
    super.key,
  });

  final Desk desk;
  final Booking booking;

  /// What the person tapped on an alert.
  final ReminderAnswer answer;

  /// The kind of the inbox row that opened this page.
  final String notice;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> with Acting {
  late Booking _booking = widget.booking;
  late String _notice = widget.notice;

  @override
  void initState() {
    super.initState();
    _checkMove();
    if (widget.answer != ReminderAnswer.open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.answer == ReminderAnswer.coming) {
          _coming();
        } else if (!_booking.hasStarted(widget.desk.now())) {
          _move();
        }
      });
    }
  }

  Future<void> _checkMove() async {
    if (_booking.move != null) return;
    final key = moveKey(_booking.id);
    final asked = await widget.desk.store.read(key);
    if (asked == null) return;
    await widget.desk.store.delete(key);
    final expires = DateTime.tryParse(asked);
    final silent = expires != null && !widget.desk.now().isBefore(expires);
    if (mounted && silent && _notice.isEmpty) {
      setState(() => _notice = 'move_expired');
    }
  }

  Future<void> _reload() async {
    final next = await loadBooking(widget.desk.api, _booking.id);
    if (mounted) setState(() => _booking = next);
  }

  Future<void> _send(String method, String action) async {
    await act(() async {
      final next = Booking.fromJson(
        await widget.desk.api.send(
          method,
          '/v1/bookings/${_booking.id}/$action',
        ),
      );
      if (mounted) setState(() => _booking = next);
    });
    widget.desk.changes.ring();
  }

  Future<void> _coming() => _send('POST', 'coming');

  Future<void> _drop() async {
    await widget.desk.store.delete(moveKey(_booking.id));
    await _send('DELETE', 'move');
  }

  Future<void> _move() async {
    await open<void>(context, MovePage(desk: widget.desk, booking: _booking));
    if (mounted) await act(_reload);
  }

  Future<void> _cancel() async {
    final gone = await open<bool>(
      context,
      CancelPage(desk: widget.desk, booking: _booking),
    );
    if (!mounted) return;
    gone == true ? Navigator.pop(context) : await act(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final booking = _booking;
    final now = widget.desk.now();
    final name = firstName(booking.trainerName);
    final day = dates.day(booking.startsAt);
    final row = BookingRow(
      booking: booking,
      title: booking.trainerName,
      sub: day,
    );
    final cancel = TextLink(
      label: booking.status == SessionStatus.requested
          ? l10n.cancelRequest
          : l10n.cancelSession,
      ends: true,
      onPressed: busy ? null : _cancel,
    );
    if (!booking.isOpen || booking.hasStarted(now)) {
      return PageFrame(
        eyebrow: day,
        title: booking.time,
        lead: booking.byTrainer
            ? l10n.trainerCancelled(name)
            : booking.isOpen
            ? l10n.sessionStarted
            : statusWord(l10n, booking.status),
        children: [row],
      );
    }
    final move = booking.move;
    if (move != null) {
      return PageFrame(
        eyebrow: l10n.statusRequested,
        title: l10n.hasToConfirm(name),
        lead: l10n.moveWaitingLead(booking.time, dates.moment(move.expiresAt)),
        error: error,
        actions: [
          PrimaryButton(
            label: l10n.backToSchedule,
            onPressed: () => Navigator.pop(context),
          ),
          TextLink(label: l10n.dropRequest, onPressed: busy ? null : _drop),
          cancel,
        ],
        children: [
          RecordRow(
            lead: hourOf(move.startsAt),
            title: booking.trainerName,
            sub: dates.day(move.startsAt),
            trailing: const StatusChip(status: SessionStatus.requested),
          ),
          row,
          if (move.askedInTime)
            Text(l10n.cancelFreeWaiting(name), style: rowQuiet),
        ],
      );
    }
    if (booking.cover && booking.coverConsent == null) {
      return CoverPage(
        desk: widget.desk,
        booking: booking,
        onAnswered: (next) => setState(() => _booking = next),
        onCancel: _cancel,
      );
    }
    if (booking.status == SessionStatus.requested) {
      return PageFrame(
        eyebrow: l10n.statusRequested,
        title: booking.time,
        lead: l10n.waitingLead(dates.weekday(booking.startsAt), name),
        error: error,
        actions: [
          CardButton(label: l10n.move, onPressed: busy ? null : _move),
          cancel,
        ],
        children: [row],
      );
    }
    final (eyebrow, title, lead) = switch (_notice) {
      'move_declined' => (
        day,
        l10n.staysBooked(booking.time),
        booking.isLate(now)
            ? l10n.moveDeclinedLate(name)
            : l10n.moveDeclinedLead(name, dates.moment(booking.deadline)),
      ),
      'move_expired' => (
        day,
        l10n.staysBooked(booking.time),
        booking.isLate(now)
            ? l10n.moveNoAnswerLate(name)
            : l10n.moveNoAnswer(name),
      ),
      'move_confirmed' => (
        l10n.statusConfirmed,
        l10n.hourIsYours(booking.time),
        l10n.moveConfirmedLead(name),
      ),
      _ when booking.coming => (
        '$day ${booking.time}',
        l10n.youAreComing,
        l10n.trainerKnowsComing(name),
      ),
      _ => (
        l10n.statusConfirmed,
        booking.time,
        l10n.dayWith(dates.weekday(booking.startsAt), booking.trainerName),
      ),
    };
    return PageFrame(
      eyebrow: eyebrow,
      title: title,
      lead: lead,
      error: error,
      actions: [
        if (booking.coming)
          PrimaryButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context),
          )
        else
          PrimaryButton(label: l10n.imComing, onPressed: busy ? null : _coming),
        CardButton(label: l10n.move, onPressed: busy ? null : _move),
        cancel,
      ],
      children: [
        row,
        if (booking.seriesId.isNotEmpty)
          Text(l10n.onlyThisDate, style: rowQuiet),
        if (booking.cover)
          LinkRow(
            title: l10n.coverTrains(firstName(booking.trainerName)),
            sub: booking.coverConsent == true
                ? l10n.coverMayRead
                : l10n.coverMayNotRead,
            onTap: () => open<void>(
              context,
              CoverPage(
                desk: widget.desk,
                booking: booking,
                sharing: true,
                onAnswered: (next) => setState(() => _booking = next),
                onCancel: _cancel,
              ),
            ),
          ),
      ],
    );
  }
}

/// Loads a session by its id, for an alert or an inbox row.
class SessionById extends StatelessWidget {
  const SessionById({
    required this.desk,
    required this.id,
    required this.builder,
    super.key,
  });

  final Desk desk;
  final String id;
  final Widget Function(Booking booking) builder;

  @override
  Widget build(BuildContext context) => Loader(
    load: () => loadBooking(desk.api, id),
    builder: (context, booking, reload) => builder(booking),
  );
}
