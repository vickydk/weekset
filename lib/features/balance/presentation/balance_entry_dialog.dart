import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';

/// What the PT typed. [reason] is the API's word for it.
typedef NewBalanceEntry = ({String reason, int delta, String note});

/// Asks for the first number, more sessions, or a correction. Pops null when
/// the PT leaves.
class BalanceEntryDialog extends StatefulWidget {
  const BalanceEntryDialog({required this.reason, super.key});

  /// `opening`, `added`, or `correction`.
  final String reason;

  @override
  State<BalanceEntryDialog> createState() => _BalanceEntryDialogState();
}

class _BalanceEntryDialogState extends State<BalanceEntryDialog> {
  final _number = TextEditingController();
  final _note = TextEditingController();
  bool _takeAway = false;
  String? _error;

  bool get _correction => widget.reason == 'correction';

  @override
  void dispose() {
    _number.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final number = int.tryParse(_number.text.trim());
    final least = widget.reason == 'opening' ? 0 : 1;
    if (number == null || number < least || number > 200) {
      setState(() => _error = 'Enter a number from $least to 200.');
      return;
    }
    final note = _note.text.trim();
    if (_correction && note.isEmpty) {
      setState(() => _error = 'Say why. The client reads it.');
      return;
    }
    if (note.length > 200) {
      setState(() => _error = 'The note is too long.');
      return;
    }
    Navigator.pop<NewBalanceEntry>(context, (
      reason: widget.reason,
      delta: _correction && _takeAway ? -number : number,
      note: note,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      scrollable: true,
      title: Text(
        switch (widget.reason) {
          'opening' => 'Sessions left now',
          'added' => 'Add sessions',
          _ => 'Correct a mistake',
        },
        style: const TextStyle(color: AppColors.paper),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_correction) ...[
            DropdownButton<bool>(
              value: _takeAway,
              dropdownColor: AppColors.card,
              items: const [
                DropdownMenuItem(value: false, child: Text('Give back')),
                DropdownMenuItem(value: true, child: Text('Take away')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _takeAway = value);
              },
            ),
            const SizedBox(height: 12),
          ],
          AppTextField(
            label: 'Sessions',
            hint: '10',
            controller: _number,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: _correction ? 'Why' : 'Note, if you want',
            hint: 'The client reads this',
            controller: _note,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.clay)),
          ],
        ],
      ),
      actions: [PrimaryButton(label: 'Save', onPressed: _save)],
    );
  }
}
