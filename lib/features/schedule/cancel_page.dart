import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../balance/balance.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_chip.dart';
import 'booking_row.dart';
import 'domain/booking.dart';

/// What a cancel would do now. The API decides it with its own clock.
class CancelPreview {
  const CancelPreview({
    required this.late,
    required this.counts,
    required this.cutoffHours,
    this.left,
  });

  final bool late;
  final bool counts;
  final int cutoffHours;

  /// The sessions left before the cancel. Null when nobody counts yet.
  final int? left;

  factory CancelPreview.fromJson(Map<String, dynamic> json, {int? left}) =>
      CancelPreview(
        late: json['late'] as bool? ?? false,
        counts: json['counts'] as bool? ?? false,
        cutoffHours: json['cancel_cutoff_hours'] as int? ?? 0,
        left: left,
      );
}

/// The person reads whether the session counts before it is cancelled. Pops
/// true after a cancel. The trainer uses it too, and then it never counts.
class CancelPage extends StatelessWidget {
  const CancelPage({required this.desk, required this.booking, super.key});

  final Desk desk;
  final Booking booking;

  bool get _isTrainer => desk.membership.role == 'trainer';

  Future<CancelPreview> _load() async {
    final preview = await desk.api.get(
      '/v1/bookings/${booking.id}/cancel-preview',
    );
    int? left;
    if (!_isTrainer) {
      try {
        final balance = await desk.api.get('/v1/balance');
        if (balance['started'] == true) left = balance['left'] as int?;
      } on Object {
        // The rule matters more than the number.
      }
    }
    return CancelPreview.fromJson(preview, left: left);
  }

  @override
  Widget build(BuildContext context) {
    return Loader(
      load: _load,
      builder: (context, preview, reload) => CancelView(
        booking: booking,
        preview: preview,
        byTrainer: _isTrainer,
        onCancel: () async {
          final json = await desk.api.post('/v1/bookings/${booking.id}/cancel');
          return Booking.fromJson(json);
        },
        onSent: (done) {
          desk.changes.ring();
          if (!done) reload();
        },
      ),
    );
  }
}

class CancelView extends StatefulWidget {
  const CancelView({
    required this.booking,
    required this.preview,
    required this.onCancel,
    this.byTrainer = false,
    this.onSent,
    super.key,
  });

  final Booking booking;
  final CancelPreview preview;
  final Future<Booking> Function() onCancel;
  final bool byTrainer;

  /// Called after the send, also when it was refused.
  final ValueChanged<bool>? onSent;

  @override
  State<CancelView> createState() => _CancelViewState();
}

class _CancelViewState extends State<CancelView> with Acting {
  Booking? _gone;

  Future<void> _cancel() async {
    Booking? gone;
    final done = await act(() async => gone = await widget.onCancel());
    if (!mounted) return;
    if (done) setState(() => _gone = gone);
    widget.onSent?.call(done);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = widget.booking;
    final preview = widget.preview;
    final dates = context.dates;
    final when = '${dates.day(booking.startsAt)} ${booking.time}';
    final other = widget.byTrainer ? booking.clientName : booking.trainerName;
    final isRequest = booking.status == SessionStatus.requested;
    final gone = _gone;
    if (gone != null) {
      final counted = gone.counts ?? false;
      return PageFrame(
        eyebrow: statusWord(l10n, gone.status),
        title: isRequest ? l10n.requestCancelled : l10n.sessionCancelled,
        lead: l10n.cancelledLead(when, firstName(other)),
        actions: [
          PrimaryButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
        children: [if (!widget.byTrainer) _effect(context, counts: counted)],
      );
    }
    final (title, lead) = isRequest
        ? (l10n.cancelRequestTitle, l10n.cancelRequestLead)
        : widget.byTrainer
        ? (l10n.trainerCancelTitle, l10n.trainerCancelLead(firstName(other)))
        : preview.counts
        ? (l10n.willCount, l10n.willCountLead(preview.cutoffHours))
        : (
            l10n.willNotCount,
            booking.move?.askedInTime ?? false
                ? l10n.cancelFreeWaiting(firstName(other))
                : preview.late
                ? l10n.lateFreeLead
                : l10n.willNotCountLead(preview.cutoffHours),
          );
    return PageFrame(
      eyebrow: l10n.cancelSession,
      title: title,
      lead: lead,
      error: error,
      actions: [
        PrimaryButton(
          label: isRequest
              ? l10n.cancelRequest
              : preview.counts
              ? l10n.cancelAndUse
              : l10n.cancelSession,
          onPressed: busy ? null : _cancel,
        ),
        CardButton(
          label: isRequest ? l10n.keepRequest : l10n.keepSession,
          onPressed: () => Navigator.pop(context, false),
        ),
      ],
      children: [
        BookingRow(booking: booking, title: other),
        if (!isRequest && !widget.byTrainer)
          _effect(context, counts: preview.counts),
        if (booking.seriesId.isNotEmpty)
          Text(l10n.onlyThisDate, style: rowQuiet),
      ],
    );
  }

  Widget _effect(BuildContext context, {required bool counts}) {
    final l10n = context.l10n;
    final left = widget.preview.left;
    return RecordRow(
      lead: counts ? '−1' : '0',
      isHour: false,
      title: counts
          ? l10n.statusLateCancel
          : widget.preview.late
          ? l10n.noCharge
          : l10n.earlyCancel,
      sub: counts ? l10n.usesOne : l10n.usesNone,
      trailing: left == null
          ? null
          : RowNote(leftText(l10n, counts ? left - 1 : left)),
    );
  }
}
