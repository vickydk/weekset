import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/status_chip.dart';
import '../../home/home.dart';

/// A client asked for the same hours every week. One answer covers every date.
class FixedWeekRequestPage extends StatefulWidget {
  const FixedWeekRequestPage({
    required this.desk,
    required this.request,
    super.key,
  });

  final Desk desk;
  final HomeRequest request;

  @override
  State<FixedWeekRequestPage> createState() => _FixedWeekRequestPageState();
}

class _FixedWeekRequestPageState extends State<FixedWeekRequestPage>
    with Acting {
  Future<void> _answer(String action) async {
    final done = await act(
      () => widget.desk.api.post(
        '/v1/booking-series/${widget.request.seriesId}/$action',
      ),
    );
    widget.desk.changes.ring();
    if (!done || !mounted) return;
    say(
      context,
      action == 'confirm' ? context.l10n.isConfirmed : context.l10n.isDeclined,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final request = widget.request;
    final days = {for (final day in request.dates) day.weekday}.toList()
      ..sort();
    final shown = request.dates.take(3).toList();
    final rest = request.dates.length - shown.length;
    return PageFrame(
      eyebrow: l10n.request,
      title: request.clientName,
      lead: request.dates.isEmpty
          ? ''
          : l10n.fixedWeekAsked(
              [for (final day in days) dates.shortWeekday(day)].join(', '),
              hourOf(request.dates.first),
              request.dates.length,
            ),
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.confirmAll,
          onPressed: busy ? null : () => _answer('confirm'),
        ),
        TextLink(
          label: l10n.declineAll,
          ends: true,
          onPressed: busy ? null : () => _answer('decline'),
        ),
      ],
      children: [
        for (final day in shown)
          RecordRow(
            lead: hourOf(day),
            title: dates.day(day),
            sub: l10n.fixedWeek,
            trailing: const StatusChip(status: SessionStatus.requested),
          ),
        if (rest > 0)
          Text(
            l10n.moreDates(rest, dates.day(request.dates.last)),
            style: rowQuiet,
          ),
      ],
    );
  }
}
