import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/auth_api.dart';
import '../../balance/balance.dart';
import '../../session_log/presentation/session_log_page.dart';
import '../booking_row.dart';
import '../cancel_page.dart';
import '../domain/booking.dart';
import '../domain/session_rules.dart';

/// One session of the trainer. What it asks depends on where the session is:
/// a request, a move, an hour ahead, an hour that passed, or an outcome.
class TrainerSessionPage extends StatefulWidget {
  const TrainerSessionPage({
    required this.desk,
    required this.booking,
    super.key,
  });

  final Desk desk;
  final Booking booking;

  @override
  State<TrainerSessionPage> createState() => _TrainerSessionPageState();
}

class _TrainerSessionPageState extends State<TrainerSessionPage> with Acting {
  late Booking _booking = widget.booking;
  bool _moveEnded = false;

  Desk get _desk => widget.desk;

  Future<void> _reload() async {
    final next = await loadBooking(_desk.api, _booking.id);
    if (mounted) setState(() => _booking = next);
  }

  Future<bool> _send(String action) async {
    final done = await act(() async {
      try {
        final json = await _desk.api.post(
          '/v1/bookings/${_booking.id}/$action',
        );
        if (mounted && json['id'] != null) {
          setState(() => _booking = Booking.fromJson(json));
        } else {
          await _reload();
        }
      } on AuthException catch (err) {
        if (err.code != 'move_closed') rethrow;
        await _reload();
        if (mounted) setState(() => _moveEnded = true);
      }
    });
    _desk.changes.ring();
    return done;
  }

  Future<void> _answer(String action, String word) async {
    if (await _send(action) && mounted && !_moveEnded) {
      say(context, word);
      Navigator.pop(context);
    }
  }

  Future<void> _log() async {
    await open<void>(context, SessionLogPage(desk: _desk, booking: _booking));
    if (mounted) await act(_reload);
  }

  Future<void> _cancel() async {
    final gone = await open<bool>(
      context,
      CancelPage(desk: _desk, booking: _booking),
    );
    if (!mounted) return;
    gone == true ? Navigator.pop(context) : await act(_reload);
  }

  void _close() => Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final booking = _booking;
    final client = firstName(booking.clientName);
    final when = '${dates.weekday(booking.startsAt)} ${booking.time}';
    final row = BookingRow(booking: booking, title: booking.clientName);
    if (_moveEnded) {
      return PageFrame(
        eyebrow: l10n.request,
        title: l10n.requestEnded,
        lead: l10n.requestEndedLead(booking.time),
        actions: [TextLink(label: l10n.back, onPressed: _close)],
        children: [row],
      );
    }
    final move = booking.move;
    if (move != null) {
      return PageFrame(
        eyebrow: l10n.request,
        title: l10n.wantsToMove(client),
        lead: l10n.answerBy(dates.moment(move.expiresAt), booking.time),
        error: error,
        actions: [
          PrimaryButton(
            label: l10n.confirmMove,
            onPressed: busy
                ? null
                : () => _answer('move/confirm', l10n.isConfirmed),
          ),
          TextLink(
            label: l10n.decline,
            ends: true,
            onPressed: busy
                ? null
                : () => _answer('move/decline', l10n.isDeclined),
          ),
        ],
        children: [
          RecordRow(
            lead: booking.time,
            title: l10n.bookedNow,
            sub: dates.day(booking.startsAt),
            trailing: StatusChip(status: booking.status),
          ),
          RecordRow(
            lead: hourOf(move.startsAt),
            title: l10n.askedFor,
            sub: dates.day(move.startsAt),
            trailing: const StatusChip(status: SessionStatus.requested),
          ),
          if (!move.askedInTime) Text(l10n.askedLate, style: rowQuiet),
        ],
      );
    }
    final now = _desk.now();
    switch (booking.status) {
      case SessionStatus.requested:
        return PageFrame(
          eyebrow: l10n.request,
          title: booking.clientName,
          lead: l10n.requestLead(when),
          error: error,
          actions: [
            PrimaryButton(
              label: l10n.confirm,
              onPressed: busy
                  ? null
                  : () => _answer('confirm', l10n.isConfirmed),
            ),
            TextLink(
              label: l10n.decline,
              ends: true,
              onPressed: busy
                  ? null
                  : () => _answer('decline', l10n.isDeclined),
            ),
          ],
          children: [row],
        );
      case SessionStatus.confirmed when booking.hasStarted(now):
        return _DidTheyTrain(
          desk: _desk,
          booking: booking,
          busy: busy,
          error: error,
          onLog: _log,
          onNoShow: () => _send('no-show'),
          onCancel: _cancel,
        );
      case SessionStatus.confirmed when booking.cover:
        return CoverSessionPage(desk: _desk, booking: booking, onLog: _log);
      case SessionStatus.confirmed:
        return PageFrame(
          eyebrow: booking.coming ? l10n.chipComing : l10n.statusConfirmed,
          title: booking.time,
          lead: l10n.dayWith(
            dates.weekday(booking.startsAt),
            booking.clientName,
          ),
          error: error,
          actions: [
            PrimaryButton(label: l10n.done, onPressed: _close),
            TextLink(label: l10n.cancelSession, ends: true, onPressed: _cancel),
          ],
          children: [
            row,
            LimitsRow(desk: _desk, booking: booking),
            Text(l10n.logAfterStart, style: rowQuiet),
          ],
        );
      case SessionStatus.completed:
        return PageFrame(
          eyebrow: '${dates.day(booking.startsAt)} ${booking.time}',
          title: booking.clientName,
          lead: l10n.logged,
          error: error,
          actions: [PrimaryButton(label: l10n.openLog, onPressed: _log)],
          children: [row],
        );
      case SessionStatus.noShow || SessionStatus.lateCancelled:
        return _Outcome(
          desk: _desk,
          booking: booking,
          busy: busy,
          error: error,
          onDone: _close,
          onWaive: () => _send('waive'),
        );
      default:
        return PageFrame(
          eyebrow: '${dates.day(booking.startsAt)} ${booking.time}',
          title: booking.clientName,
          lead: statusWord(l10n, booking.status),
          actions: [PrimaryButton(label: l10n.done, onPressed: _close)],
          children: [row],
        );
    }
  }
}

/// The balance of the client of a session. Null for a cover trainer.
Future<Balance?> clientBalance(Backend api, Booking booking) async {
  if (booking.cover || booking.clientId.isEmpty) return null;
  return Balance.fromJson(
    await api.get('/v1/clients/${booking.clientId}/balance'),
  );
}

class _DidTheyTrain extends StatelessWidget {
  const _DidTheyTrain({
    required this.desk,
    required this.booking,
    required this.busy,
    required this.error,
    required this.onLog,
    required this.onNoShow,
    required this.onCancel,
  });

  final Desk desk;
  final Booking booking;
  final bool busy;
  final String? error;
  final VoidCallback onLog;
  final VoidCallback onNoShow;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final client = firstName(booking.clientName);
    return Quiet(
      load: () => (
        clientBalance(desk.api, booking),
        booking.cover ? Future<SessionRules?>.value() : loadRules(desk.api),
      ).wait,
      builder: (context, data) {
        final balance = data?.$1;
        final noShowFree = data?.$2?.noShowCounts == false;
        return PageFrame(
          eyebrow: '${context.dates.weekday(booking.startsAt)} ${booking.time}',
          title: l10n.didClientTrain(client),
          lead: l10n.didClientTrainLead(client),
          error: error,
          actions: [
            PrimaryButton(label: l10n.openLog, onPressed: busy ? null : onLog),
            CardButton(
              label: l10n.markNoShow,
              onPressed: busy ? null : onNoShow,
            ),
            // The hour did not happen, and that was not the client's doing.
            if (!booking.cover)
              TextLink(
                label: l10n.cancelSession,
                ends: true,
                onPressed: busy ? null : onCancel,
              ),
          ],
          children: [
            BookingRow(
              booking: booking,
              title: booking.clientName,
              sub: balance == null ? null : balanceTitle(l10n, balance),
            ),
            Text(
              noShowFree
                  ? l10n.noShowIsFree
                  : balance != null && balance.started
                  ? l10n.eitherUsesOne(balance.left, balance.left - 1)
                  : l10n.canWaiveLater,
              style: rowQuiet,
            ),
          ],
        );
      },
    );
  }
}

/// A no-show or a late cancel, and what it did to the balance.
class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.desk,
    required this.booking,
    required this.busy,
    required this.error,
    required this.onDone,
    required this.onWaive,
  });

  final Desk desk;
  final Booking booking;
  final bool busy;
  final String? error;
  final VoidCallback onDone;
  final VoidCallback onWaive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counts = booking.counts ?? false;
    final noShow = booking.status == SessionStatus.noShow;
    return Quiet(
      // A waive changes the number, so it is asked again.
      key: ValueKey(counts),
      load: () => clientBalance(desk.api, booking),
      builder: (context, balance) {
        final left = balance != null && balance.started ? balance.left : null;
        return PageFrame(
          eyebrow: '${context.dates.weekday(booking.startsAt)} ${booking.time}',
          title: noShow ? l10n.markedNoShow : l10n.statusLateCancel,
          lead: [
            counts ? l10n.thisUsedOne : l10n.thisUsedNone,
            if (left != null)
              l10n.clientNowHas(
                firstName(booking.clientName),
                leftText(l10n, left),
              ),
          ].join(' '),
          error: error,
          actions: [
            PrimaryButton(label: l10n.done, onPressed: onDone),
            if (counts)
              TextLink(label: l10n.waive, onPressed: busy ? null : onWaive),
          ],
          children: [
            RecordRow(
              isHour: false,
              lead: counts ? '−1' : '0',
              title: noShow ? l10n.statusNoShow : l10n.statusLateCancel,
              sub: counts ? l10n.usesOne : l10n.usesNone,
              trailing: left == null ? null : RowNote(leftText(l10n, left)),
            ),
          ],
        );
      },
    );
  }
}

/// The client's limits before a session, when this trainer may read them.
class LimitsRow extends StatelessWidget {
  const LimitsRow({required this.desk, required this.booking, super.key});

  final Desk desk;
  final Booking booking;

  @override
  Widget build(BuildContext context) => Quiet(
    load: () => desk.api.get('/v1/bookings/${booking.id}/training-profile'),
    builder: (context, json) {
      final limits = json?['limits'] as String? ?? '';
      if (limits.isEmpty) return const SizedBox.shrink();
      return ValueRow(label: context.l10n.limits, value: limits);
    },
  );
}

/// A session taken over from another trainer, once.
class CoverSessionPage extends StatelessWidget {
  const CoverSessionPage({
    required this.desk,
    required this.booking,
    required this.onLog,
    super.key,
  });

  final Desk desk;
  final Booking booking;
  final VoidCallback onLog;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final own = firstName(booking.coverFor);
    final started = booking.hasStarted(desk.now());
    return Loader(
      load: () => desk.api.get('/v1/bookings/${booking.id}/training-profile'),
      builder: (context, json, reload) {
        final shared = json['shared'] as bool? ?? false;
        String text(String key) {
          final said = json[key] as String? ?? '';
          return said.isEmpty ? l10n.nothingWritten : said;
        }

        return PageFrame(
          eyebrow: '${dates.weekday(booking.startsAt)} ${booking.time}',
          title: shared ? booking.clientName : l10n.nothingShared,
          lead: shared
              ? l10n.coverSharedLead(own)
              : l10n.nothingSharedLead(firstName(booking.clientName)),
          actions: [
            if (started)
              PrimaryButton(label: l10n.openLog, onPressed: onLog)
            else
              PrimaryButton(
                label: l10n.done,
                onPressed: () => Navigator.pop(context),
              ),
          ],
          children: [
            BookingRow(
              booking: booking,
              title: booking.clientName,
              sub: l10n.coverFor(own),
            ),
            if (shared) ...[
              ValueRow(label: l10n.limits, value: text('limits')),
              ValueRow(label: l10n.goal, value: text('goal')),
            ],
            if (!started) Text(l10n.logAfterStart, style: rowQuiet),
          ],
        );
      },
    );
  }
}
