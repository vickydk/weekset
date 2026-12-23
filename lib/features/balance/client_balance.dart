import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../schedule/domain/session_rules.dart';
import 'balance.dart';
import 'balance_view.dart';

/// The client reads their balance. They can report a row, never change one.
class ClientBalancePage extends StatelessWidget {
  const ClientBalancePage({
    required this.desk,
    required this.trainerName,
    super.key,
  });

  final Desk desk;
  final String trainerName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader(
      load: () => (
        desk.api.get('/v1/balance').then(Balance.fromJson),
        loadRules(desk.api),
      ).wait,
      builder: (context, data, reload) {
        final (balance, rules) = data;
        void report(LedgerEntry entry) => open<void>(
          context,
          ReportMistakePage(
            desk: desk,
            balance: balance,
            entry: entry,
            trainerName: trainerName,
          ),
        );
        return BalanceView(
          balance: balance,
          eyebrow: l10n.balance,
          notStarted: l10n.notCountedLead(trainerName),
          onEntry: report,
          rules: rules?.words(l10n) ?? '',
          actions: [
            if (balance.entries.isNotEmpty)
              TextLink(
                label: l10n.reportMistake,
                onPressed: () => report(balance.entries.first),
              ),
          ],
        );
      },
    );
  }
}

class ReportMistakePage extends StatefulWidget {
  const ReportMistakePage({
    required this.desk,
    required this.balance,
    required this.entry,
    required this.trainerName,
    super.key,
  });

  final Desk desk;
  final Balance balance;
  final LedgerEntry entry;
  final String trainerName;

  @override
  State<ReportMistakePage> createState() => _ReportMistakePageState();
}

class _ReportMistakePageState extends State<ReportMistakePage> with Acting {
  final _note = TextEditingController();
  late LedgerEntry _entry = widget.entry;
  bool _sent = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_note.text.trim().isEmpty) {
      return refuse(context.l10n.writeWhatIsWrong);
    }
    final done = await act(
      () => widget.desk.api.post('/v1/balance/entries/${_entry.id}/report', {
        'note': _note.text.trim(),
      }),
    );
    if (done && mounted) setState(() => _sent = true);
  }

  Future<void> _choose() async {
    final next = await open<LedgerEntry>(
      context,
      Builder(
        builder: (context) => BalanceView(
          balance: widget.balance,
          eyebrow: context.l10n.chooseEntry,
          notStarted: '',
          onEntry: (entry) => Navigator.pop(context, entry),
        ),
      ),
    );
    if (next != null && mounted) setState(() => _entry = next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = widget.trainerName;
    if (_sent) {
      return PageFrame(
        eyebrow: l10n.balance,
        title: l10n.hasYourNote(name),
        lead: l10n.reportedLead(widget.balance.left, name),
        actions: [
          PrimaryButton(
            label: l10n.done,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
    return PageFrame(
      eyebrow: l10n.balance,
      title: l10n.reportMistake,
      lead: l10n.reportLead(name),
      error: error,
      actions: [
        PrimaryButton(label: l10n.sendTo(name), onPressed: busy ? null : _send),
        TextLink(label: l10n.cancel, onPressed: () => Navigator.pop(context)),
      ],
      children: [
        ValueRow(
          label: l10n.entry,
          value:
              '${reasonWord(l10n, _entry.reason)}, ${entryWhen(context, _entry)}',
          onTap: _choose,
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.whatIsWrong,
          hint: l10n.whatIsWrongHint,
          controller: _note,
          maxLines: 4,
          maxLength: 200,
        ),
      ],
    );
  }
}
