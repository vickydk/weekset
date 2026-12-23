import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/primary_button.dart';
import '../../auth/auth_api.dart';
import '../../auth/session_controller.dart';
import '../domain/session_balance.dart';
import 'balance_entry_dialog.dart';
import 'balance_view.dart';

/// One client's sessions. The PT passes the client. A client passes nothing
/// and reads their own.
class BalanceScreen extends StatefulWidget {
  const BalanceScreen({
    required this.session,
    this.clientId,
    this.clientName = '',
    super.key,
  });

  final SessionController session;
  final String? clientId;
  final String clientName;

  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  SessionBalance? _balance;
  String _rules = '';
  bool _failed = false;
  bool _busy = false;

  bool get _isTrainer => widget.clientId != null;
  AuthApi get _api => widget.session.api;
  String get _token => widget.session.accessToken ?? '';
  String? get _center => widget.session.centerHeader;

  @override
  void initState() {
    super.initState();
    _load();
    if (!_isTrainer) _loadRules();
  }

  Future<void> _load() async {
    try {
      final balance = await _api.balance(
        accessToken: _token,
        clientId: widget.clientId,
        centerId: _center,
      );
      if (mounted) {
        setState(() {
          _balance = balance;
          _failed = false;
        });
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _loadRules() async {
    try {
      final policy = await _api.sessionPolicy(
        accessToken: _token,
        centerId: _center,
      );
      if (mounted) setState(() => _rules = policy.summary);
    } on Object {
      // The balance is still worth reading without the rule.
    }
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Runs one change at a time and reads the balance again.
  Future<void> _change(Future<void> Function() change) async {
    if (_busy) return;
    _busy = true;
    try {
      await change();
    } on AuthException catch (err) {
      _say(
        err.status == 409
            ? 'The balance changed. Here is the latest.'
            : 'Not saved. Try again.',
      );
    } on Object {
      // The answer can get lost after the change was saved.
      _say('No answer. Check the list before you try again.');
    } finally {
      _busy = false;
    }
    await _load();
  }

  Future<void> _enter(String reason) async {
    final entry = await showDialog<NewBalanceEntry>(
      context: context,
      builder: (context) => BalanceEntryDialog(reason: reason),
    );
    if (entry == null) return;
    await _change(
      () => _api.addBalanceEntry(
        accessToken: _token,
        clientId: widget.clientId!,
        reason: entry.reason,
        delta: entry.delta,
        note: entry.note,
        centerId: _center,
      ),
    );
  }

  Future<void> _validUntil() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final saved = DateTime.tryParse(_balance?.validUntil ?? '');
    final picked = await showDatePicker(
      context: context,
      initialDate: saved == null || saved.isBefore(today)
          ? DateTime(now.year, now.month + 3, now.day)
          : saved,
      firstDate: today,
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    String two(int value) => value.toString().padLeft(2, '0');
    await _change(
      () => _api.setValidUntil(
        accessToken: _token,
        clientId: widget.clientId!,
        date: '${picked.year}-${two(picked.month)}-${two(picked.day)}',
        centerId: _center,
      ),
    );
  }

  Future<void> _report(BalanceEntry entry) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: 'Tell your PT?',
        message:
            '${entry.label}, ${entry.change}. '
            'Your PT is told that this line looks wrong.',
        confirm: 'Tell my PT',
      ),
    );
    if (sure != true) return;
    await _change(() async {
      await _api.reportBalanceEntry(
        accessToken: _token,
        id: entry.id,
        centerId: _center,
      );
      _say('Your PT was told.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final balance = _balance;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.paper,
        title: Text(_isTrainer ? widget.clientName : 'Your sessions'),
      ),
      body: SafeArea(
        child: balance != null
            ? BalanceView(
                balance: balance,
                rules: _rules,
                onStart: _isTrainer ? () => _enter('opening') : null,
                onAdd: _isTrainer ? () => _enter('added') : null,
                onCorrect: _isTrainer ? () => _enter('correction') : null,
                onValidUntil: _isTrainer ? _validUntil : null,
                onReport: _isTrainer ? null : _report,
              )
            : Padding(
                padding: const EdgeInsets.all(24),
                child: _failed
                    ? Column(
                        children: [
                          const EmptyState(
                            title: 'The balance did not load',
                            message: 'Check the connection.',
                          ),
                          const SizedBox(height: 16),
                          PrimaryButton(label: 'Try again', onPressed: _load),
                        ],
                      )
                    : const Text(
                        'Loading the balance',
                        style: TextStyle(color: AppColors.muted, fontSize: 14),
                      ),
              ),
      ),
    );
  }
}
