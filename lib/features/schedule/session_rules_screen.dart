import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import 'session_policy.dart';

/// The PT decides when a cancel is late and what counts.
class SessionRulesScreen extends StatefulWidget {
  const SessionRulesScreen({
    required this.onLoad,
    required this.onSave,
    super.key,
  });

  final Future<SessionPolicy> Function() onLoad;
  final Future<void> Function(SessionPolicy policy) onSave;

  @override
  State<SessionRulesScreen> createState() => _SessionRulesScreenState();
}

class _SessionRulesScreenState extends State<SessionRulesScreen> {
  SessionPolicy? _policy;
  bool _failed = false;
  bool _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final policy = await widget.onLoad();
      if (mounted) setState(() => _policy = policy);
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _change(SessionPolicy policy) {
    setState(() {
      _policy = policy;
      _message = null;
    });
  }

  Future<void> _save(SessionPolicy policy) async {
    setState(() {
      _saving = true;
      _message = null;
    });
    String message;
    try {
      await widget.onSave(policy);
      message = 'Saved.';
    } on Object {
      message = 'Not saved. Try again.';
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final policy = _policy;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.charcoal,
        foregroundColor: AppColors.paper,
        title: const Text('Session rules'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: policy != null
              ? _form(policy)
              : _failed
              ? [
                  const EmptyState(
                    title: 'Your rules did not load',
                    message: 'Check the connection.',
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Try again',
                    onPressed: () {
                      setState(() => _failed = false);
                      _load();
                    },
                  ),
                ]
              : const [
                  Text(
                    'Loading your rules',
                    style: TextStyle(color: AppColors.muted, fontSize: 14),
                  ),
                ],
        ),
      ),
    );
  }

  List<Widget> _form(SessionPolicy policy) {
    final hours = {0, 2, 4, 6, 12, 24, 48, policy.cutoffHours}.toList()..sort();
    return [
      const Text(
        'A cancel is late',
        style: TextStyle(color: AppColors.paper, fontSize: 16),
      ),
      DropdownButton<int>(
        value: policy.cutoffHours,
        isExpanded: true,
        dropdownColor: AppColors.card,
        items: [
          for (final hour in hours)
            DropdownMenuItem(
              value: hour,
              child: Text(
                hour == 0 ? 'Never' : 'Less than $hour hours before',
                style: const TextStyle(color: AppColors.paper),
              ),
            ),
        ],
        onChanged: (value) {
          if (value == null) return;
          _change(
            SessionPolicy(
              cutoffHours: value,
              lateCancelCounts: policy.lateCancelCounts,
              noShowCounts: policy.noShowCounts,
            ),
          );
        },
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'A late cancel counts',
          style: TextStyle(color: AppColors.paper, fontSize: 16),
        ),
        value: policy.lateCancelCounts,
        onChanged: (value) => _change(
          SessionPolicy(
            cutoffHours: policy.cutoffHours,
            lateCancelCounts: value,
            noShowCounts: policy.noShowCounts,
          ),
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text(
          'A no-show counts',
          style: TextStyle(color: AppColors.paper, fontSize: 16),
        ),
        value: policy.noShowCounts,
        onChanged: (value) => _change(
          SessionPolicy(
            cutoffHours: policy.cutoffHours,
            lateCancelCounts: policy.lateCancelCounts,
            noShowCounts: value,
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text(
        'Your clients read this',
        style: TextStyle(color: AppColors.muted, fontSize: 14),
      ),
      const SizedBox(height: 4),
      Text(
        policy.summary,
        style: const TextStyle(color: AppColors.paper, fontSize: 16),
      ),
      const SizedBox(height: 8),
      const Text(
        'A change does not rewrite sessions that are over.',
        style: TextStyle(color: AppColors.muted, fontSize: 14),
      ),
      if (_message != null) ...[
        const SizedBox(height: 12),
        Text(
          _message!,
          style: const TextStyle(color: AppColors.paper, fontSize: 16),
        ),
      ],
      const SizedBox(height: 24),
      PrimaryButton(
        label: _saving ? 'Saving' : 'Save rules',
        onPressed: _saving ? null : () => _save(policy),
      ),
    ];
  }
}
