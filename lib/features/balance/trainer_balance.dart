import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import 'balance.dart';
import 'balance_view.dart';

Future<(String name, Balance balance)> loadClientBalance(
  Backend api,
  String clientId,
) async {
  final (client, balance) = await (
    api.get('/v1/clients/$clientId'),
    api.get('/v1/clients/$clientId/balance'),
  ).wait;
  return (client['name'] as String? ?? '', Balance.fromJson(balance));
}

/// The balance of one client, for their trainer.
class TrainerBalancePage extends StatelessWidget {
  const TrainerBalancePage({
    required this.desk,
    required this.clientId,
    super.key,
  });

  final Desk desk;
  final String clientId;

  @override
  Widget build(BuildContext context) => Loader(
    listen: desk.changes,
    load: () => loadClientBalance(desk.api, clientId),
    builder: (context, data, reload) {
      final l10n = context.l10n;
      final (name, balance) = data;
      return BalanceView(
        balance: balance,
        eyebrow: name,
        notStarted: l10n.notStartedTrainer(firstName(name)),
        actions: [
          PrimaryButton(
            label: balance.started ? l10n.addSessions : l10n.setOpening,
            onPressed: () => open<void>(
              context,
              AddSessionsPage(
                desk: desk,
                clientId: clientId,
                clientName: name,
                balance: balance,
              ),
            ),
          ),
          if (balance.started)
            CardButton(
              label: l10n.correctBalance,
              onPressed: () => open<void>(
                context,
                CorrectBalancePage(
                  desk: desk,
                  clientId: clientId,
                  clientName: name,
                  balance: balance,
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Adds sessions, or sets the first number. No money is involved.
class AddSessionsPage extends StatefulWidget {
  const AddSessionsPage({
    required this.desk,
    required this.clientId,
    required this.clientName,
    required this.balance,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String clientName;
  final Balance balance;

  @override
  State<AddSessionsPage> createState() => _AddSessionsPageState();
}

class _AddSessionsPageState extends State<AddSessionsPage> with Acting {
  final _count = TextEditingController();
  late String _until = widget.balance.validUntil;
  bool _added = false;

  @override
  void dispose() {
    _count.dispose();
    super.dispose();
  }

  int? get _number => int.tryParse(_count.text.trim());

  Future<void> _pickDate() async {
    final now = widget.desk.now();
    final picked = await showDatePicker(
      context: context,
      locale: Localizations.maybeLocaleOf(context),
      initialDate: DateTime.tryParse(_until) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) setState(() => _until = localDate(picked));
  }

  Future<void> _save() async {
    final started = widget.balance.started;
    final count = _number;
    if (count == null || count < (started ? 1 : 0) || count > 500) {
      return refuse(context.l10n.checkCount);
    }
    final path = '/v1/clients/${widget.clientId}/balance';
    final done = await act(() async {
      // A second try after a lost date does not add the sessions twice.
      if (!_added) {
        await widget.desk.api.post('$path/entries', {
          'reason': started ? 'added' : 'opening',
          'delta': count,
          'note': '',
        });
        _added = true;
      }
      if (_until != widget.balance.validUntil) {
        await widget.desk.api.put('$path/valid-until', {'valid_until': _until});
      }
    });
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final balance = widget.balance;
    final count = _number ?? 0;
    final next = (balance.started ? balance.left : 0) + count;
    final name = firstName(widget.clientName);
    return PageFrame(
      eyebrow: widget.clientName,
      title: balance.started ? l10n.addSessions : l10n.setOpening,
      lead: balance.started
          ? l10n.addSessionsLead(leftText(l10n, balance.left), name)
          : l10n.openingLead(name),
      error: error,
      actions: [
        PrimaryButton(
          label: balance.started && count > 0
              ? l10n.addCount(count)
              : l10n.save,
          onPressed: busy ? null : _save,
        ),
        TextLink(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
      ],
      children: [
        AppTextField(
          label: balance.started ? l10n.sessionsToAdd : l10n.sessionsLeftNow,
          hint: '10',
          controller: _count,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        ValueRow(
          label: l10n.validUntilOptional,
          value: _until.isEmpty ? l10n.noDate : context.dates.dateOf(_until),
          onTap: _pickDate,
        ),
        if (_until.isNotEmpty)
          TextLink(
            label: l10n.removeDate,
            onPressed: () => setState(() => _until = ''),
          ),
        ValueRow(
          label: l10n.newBalance,
          value: balanceTitle(l10n, Balance(started: true, left: next)),
        ),
      ],
    );
  }
}

/// Fixes a mistake with a new row. Old rows always stay.
class CorrectBalancePage extends StatefulWidget {
  const CorrectBalancePage({
    required this.desk,
    required this.clientId,
    required this.clientName,
    required this.balance,
    this.change = 1,
    super.key,
  });

  final Desk desk;
  final String clientId;
  final String clientName;
  final Balance balance;
  final int change;

  @override
  State<CorrectBalancePage> createState() => _CorrectBalancePageState();
}

class _CorrectBalancePageState extends State<CorrectBalancePage> with Acting {
  late int _change = widget.change;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _step(int by) => setState(() {
    _change += by;
    // A correction of nothing is no correction.
    if (_change == 0) _change += by;
  });

  Future<void> _save() async {
    final note = _note.text.trim();
    if (note.isEmpty) return refuse(context.l10n.noteRequired);
    final done = await act(
      () => widget.desk.api.post(
        '/v1/clients/${widget.clientId}/balance/entries',
        {'reason': 'correction', 'delta': _change, 'note': note},
      ),
    );
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: widget.clientName,
      title: l10n.correctBalance,
      lead: l10n.correctLead(firstName(widget.clientName)),
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.saveCorrection,
          onPressed: busy ? null : _save,
        ),
        TextLink(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
      ],
      children: [
        LinkRow(
          title: signed(_change),
          sub: l10n.change,
          trailing: StepButtons(
            onLess: () => _step(-1),
            onMore: () => _step(1),
            less: l10n.less,
            more: l10n.more,
          ),
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.noteRequiredLabel,
          hint: l10n.correctionHint,
          controller: _note,
          maxLines: 3,
          maxLength: 200,
        ),
        const SizedBox(height: 8),
        ValueRow(
          label: l10n.newBalance,
          value: balanceTitle(
            l10n,
            Balance(started: true, left: widget.balance.left + _change),
          ),
        ),
      ],
    );
  }
}

/// Two buttons that change a number.
class StepButtons extends StatelessWidget {
  const StepButtons({
    required this.onLess,
    required this.onMore,
    required this.less,
    required this.more,
    super.key,
  });

  final VoidCallback? onLess;
  final VoidCallback? onMore;

  /// What a screen reader says.
  final String less;
  final String more;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: less,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onLess,
        icon: const Icon(Icons.remove),
      ),
      IconButton(
        tooltip: more,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        onPressed: onMore,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}

/// A client has two sessions left, or their date is near.
class LowBalancePage extends StatelessWidget {
  const LowBalancePage({required this.desk, required this.clientId, super.key});

  final Desk desk;
  final String clientId;

  @override
  Widget build(BuildContext context) => Loader(
    listen: desk.changes,
    load: () => loadClientBalance(desk.api, clientId),
    builder: (context, data, reload) {
      final l10n = context.l10n;
      final (name, balance) = data;
      final until = context.dates.dateOf(balance.validUntil);
      return PageFrame(
        eyebrow: l10n.notice,
        title: l10n.clientHas(firstName(name), leftText(l10n, balance.left)),
        lead: [
          l10n.talkAboutNext,
          if (until.isNotEmpty) l10n.validUntilDot(until),
        ].join(' '),
        actions: [
          PrimaryButton(
            label: l10n.addSessions,
            onPressed: () => open<void>(
              context,
              AddSessionsPage(
                desk: desk,
                clientId: clientId,
                clientName: name,
                balance: balance,
              ),
            ),
          ),
          CardButton(
            label: l10n.close,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}

/// A client says a row is wrong. The trainer decides.
class MistakeNotePage extends StatelessWidget {
  const MistakeNotePage({
    required this.desk,
    required this.clientId,
    super.key,
  });

  final Desk desk;
  final String clientId;

  @override
  Widget build(BuildContext context) => Loader(
    load: () => loadClientBalance(desk.api, clientId),
    builder: (context, data, reload) {
      final l10n = context.l10n;
      final (name, balance) = data;
      final client = firstName(name);
      LedgerEntry? entry;
      for (final row in balance.entries) {
        if (row.clientNote.isNotEmpty) {
          entry = row;
          break;
        }
      }
      return PageFrame(
        eyebrow: name,
        title: l10n.clientSentNote(client),
        lead: l10n.checkEntry,
        actions: [
          PrimaryButton(
            label: l10n.correctBalance,
            onPressed: () async {
              final saved = await open<bool>(
                context,
                CorrectBalancePage(
                  desk: desk,
                  clientId: clientId,
                  clientName: name,
                  balance: balance,
                  // The usual fix gives back what the row took.
                  change: (entry?.delta ?? -1) < 0 ? 1 : -1,
                ),
              );
              if (saved == true && context.mounted) Navigator.pop(context);
            },
          ),
          CardButton(
            label: l10n.keepBalance,
            onPressed: () => Navigator.pop(context),
          ),
        ],
        children: [
          if (entry != null) ...[
            ValueRow(
              label: l10n.entry,
              value:
                  '${reasonWord(l10n, entry.reason)}, '
                  '${entryWhen(context, entry)}',
            ),
            ValueRow(label: l10n.noteFrom(client), value: entry.clientNote),
          ],
          ValueRow(label: l10n.balance, value: balanceTitle(l10n, balance)),
        ],
      );
    },
  );
}
