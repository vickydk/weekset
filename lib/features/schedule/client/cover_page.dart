import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../booking_row.dart';
import '../domain/booking.dart';

/// Another trainer takes one session. The client decides what that trainer
/// reads. No answer means no.
class CoverPage extends StatefulWidget {
  const CoverPage({
    required this.desk,
    required this.booking,
    required this.onAnswered,
    required this.onCancel,
    this.sharing = false,
    super.key,
  });

  final Desk desk;
  final Booking booking;
  final ValueChanged<Booking> onAnswered;
  final VoidCallback onCancel;

  /// Opens on the question, to change an answer.
  final bool sharing;

  @override
  State<CoverPage> createState() => _CoverPageState();
}

class _CoverPageState extends State<CoverPage> with Acting {
  late bool _sharing = widget.sharing;

  Future<void> _answer(bool share) async {
    Booking? next;
    final done = await act(() async {
      next = Booking.fromJson(
        await widget.desk.api.put(
          '/v1/bookings/${widget.booking.id}/cover-consent',
          {'share': share},
        ),
      );
    });
    widget.desk.changes.ring();
    if (!done || !mounted) return;
    if (widget.sharing) Navigator.pop(context);
    widget.onAnswered(next!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = widget.booking;
    final cover = firstName(booking.trainerName);
    final own = firstName(booking.coverFor);
    final eyebrow = '${context.dates.day(booking.startsAt)} ${booking.time}';
    if (!_sharing) {
      return PageFrame(
        eyebrow: eyebrow,
        title: l10n.coverTrains(booking.trainerName),
        lead: l10n.coverLead(own),
        actions: [
          PrimaryButton(
            label: l10n.continueLabel,
            onPressed: () => setState(() => _sharing = true),
          ),
          TextLink(
            label: l10n.cancelSession,
            ends: true,
            onPressed: widget.onCancel,
          ),
        ],
        children: [
          BookingRow(
            booking: booking,
            title: booking.trainerName,
            sub: l10n.coverFor(own),
          ),
        ],
      );
    }
    return PageFrame(
      eyebrow: eyebrow,
      title: l10n.shareWith(booking.trainerName),
      lead: l10n.shareLead(cover),
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.shareYes(cover),
          onPressed: busy ? null : () => _answer(true),
        ),
        CardButton(
          label: l10n.shareNo,
          onPressed: busy ? null : () => _answer(false),
        ),
      ],
      children: [
        _Profile(desk: widget.desk),
        ValueRow(label: l10n.lastSession, value: l10n.lastSessionShared),
      ],
    );
  }
}

/// The client's own words, so they see exactly what would be shared.
class _Profile extends StatelessWidget {
  const _Profile({required this.desk});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Quiet(
      load: () => desk.api.get('/v1/training-profile'),
      builder: (context, json) {
        // Nothing is claimed about words that did not arrive.
        if (json == null) return const SizedBox.shrink();
        String text(String key) {
          final said = json[key] as String? ?? '';
          return said.isEmpty ? l10n.nothingWritten : said;
        }

        return Column(
          children: [
            ValueRow(label: l10n.goal, value: text('goal')),
            ValueRow(label: l10n.limits, value: text('limits')),
          ],
        );
      },
    );
  }
}
