import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/widgets/page_frame.dart';
import 'balance.dart';

/// Every change of the balance, newest first. The client and the trainer read
/// the same rows.
class BalanceView extends StatelessWidget {
  const BalanceView({
    required this.balance,
    required this.eyebrow,
    required this.notStarted,
    this.actions = const [],
    this.onEntry,
    this.rules = '',
    super.key,
  });

  final Balance balance;
  final String eyebrow;
  final String notStarted;
  final List<Widget> actions;
  final ValueChanged<LedgerEntry>? onEntry;

  /// When a missed session counts, for the client.
  final String rules;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final until = context.dates.dateOf(balance.validUntil);
    return PageFrame(
      eyebrow: eyebrow,
      title: balanceTitle(l10n, balance),
      lead: !balance.started
          ? notStarted
          : until.isEmpty
          ? l10n.newestFirst
          : l10n.validUntilNewest(until),
      actions: actions,
      children: [
        if (rules.isNotEmpty) ...[
          Text(rules, style: rowQuiet),
          const SizedBox(height: 16),
        ],
        for (final entry in balance.entries)
          EntryRow(
            entry: entry,
            onTap: onEntry == null ? null : () => onEntry!(entry),
          ),
      ],
    );
  }
}

class EntryRow extends StatelessWidget {
  const EntryRow({required this.entry, this.onTap, super.key});

  final LedgerEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RecordRow(
      isHour: false,
      lead: signed(entry.delta),
      title: reasonWord(l10n, entry.reason),
      sub: [
        entryWhen(context, entry),
        if (entry.note.isNotEmpty) entry.note,
        if (entry.clientNote.isNotEmpty) l10n.clientWrote(entry.clientNote),
      ].join('\n'),
      trailing: RowNote(leftText(l10n, entry.left)),
      onTap: onTap,
    );
  }
}

/// "Mon 21 Dec, 07:00" for a session, "Mon 14 Dec, by Alex" for the rest.
String entryWhen(BuildContext context, LedgerEntry entry) {
  final session = entry.sessionAt;
  if (session != null && entry.reason != 'waived') {
    return context.dates.moment(session);
  }
  final day = context.dates.day(session ?? entry.createdAt);
  return entry.actorName.isEmpty
      ? day
      : context.l10n.byPerson(day, entry.actorName.split(' ').first);
}

/// "+10" and "−1", with a real minus sign.
String signed(int delta) => delta < 0 ? '−${-delta}' : '+$delta';
