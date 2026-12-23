import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../domain/clients_page.dart';

/// The PT names a client and gets one invite to send.
class AddClientScreen extends StatefulWidget {
  const AddClientScreen({required this.onCreate, super.key});

  final Future<NewClientInvite> Function(String clientName) onCreate;

  @override
  State<AddClientScreen> createState() => _AddClientScreenState();
}

class _AddClientScreenState extends State<AddClientScreen> {
  final _name = TextEditingController();
  NewClientInvite? _invite;
  bool _busy = false;
  bool _copied = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = "Enter the client's name.");
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    NewClientInvite? invite;
    try {
      invite = await widget.onCreate(name);
    } on Object {
      // The message below covers it. The name stays in the field.
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _invite = invite;
      _error = invite == null ? 'No invite yet. Try again.' : null;
    });
  }

  Future<void> _copy(NewClientInvite invite) async {
    await Clipboard.setData(ClipboardData(text: invite.message));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final invite = _invite;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.paper,
        title: Text(invite == null ? 'Add client' : 'Invite ready'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: invite == null ? _form() : _ready(invite),
        ),
      ),
    );
  }

  List<Widget> _form() {
    return [
      AppTextField(label: 'Client name', hint: 'Maya Chen', controller: _name),
      const SizedBox(height: 8),
      const Text(
        'The name is for your list. The client uses their own account.',
        style: TextStyle(color: AppColors.muted, fontSize: 14),
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: AppColors.clay)),
      ],
      const SizedBox(height: 24),
      PrimaryButton(
        label: _busy ? 'Creating' : 'Create invite',
        onPressed: _busy ? null : _create,
      ),
    ];
  }

  List<Widget> _ready(NewClientInvite invite) {
    return [
      Text(
        'Send this to ${invite.clientName}. It works once, for seven days, '
        'and it is shown only now.',
        style: const TextStyle(
          color: AppColors.muted,
          fontSize: 16,
          height: 1.4,
        ),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: SelectableText(
          invite.message,
          style: const TextStyle(color: AppColors.paper, fontSize: 16),
        ),
      ),
      const SizedBox(height: 24),
      PrimaryButton(
        label: _copied ? 'Copied' : 'Copy message',
        onPressed: () => _copy(invite),
      ),
      SecondaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
    ];
  }
}
