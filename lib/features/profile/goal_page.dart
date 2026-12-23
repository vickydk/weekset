import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';

/// What a client trains for, and what hurts. Only the client and their trainer
/// read it.
class TrainingProfile {
  const TrainingProfile({
    this.goal = '',
    this.limits = '',
    this.checkedOn = '',
  });

  final String goal;
  final String limits;

  /// The last day somebody confirmed it, or empty.
  final String checkedOn;

  bool get isEmpty => goal.isEmpty && limits.isEmpty;

  /// Limits older than this may be wrong.
  bool isOld(DateTime now) {
    final day = DateTime.tryParse(checkedOn);
    return day != null && now.difference(day).inDays >= 90;
  }

  factory TrainingProfile.fromJson(Map<String, dynamic> json) =>
      TrainingProfile(
        goal: json['goal'] as String? ?? '',
        limits: json['limits'] as String? ?? '',
        checkedOn: json['checked_on'] as String? ?? '',
      );
}

class GoalPage extends StatelessWidget {
  const GoalPage({
    required this.desk,
    required this.otherName,
    this.clientId,
    super.key,
  });

  final Desk desk;

  /// The trainer for a client, the client for a trainer.
  final String otherName;
  final String? clientId;

  String get _path => clientId == null
      ? '/v1/training-profile'
      : '/v1/clients/$clientId/training-profile';

  @override
  Widget build(BuildContext context) => Loader(
    load: () async => TrainingProfile.fromJson(await desk.api.get(_path)),
    builder: (context, profile, reload) => _Goal(
      desk: desk,
      path: _path,
      profile: profile,
      otherName: otherName,
      own: clientId == null,
    ),
  );
}

class _Goal extends StatefulWidget {
  const _Goal({
    required this.desk,
    required this.path,
    required this.profile,
    required this.otherName,
    required this.own,
  });

  final Desk desk;
  final String path;
  final TrainingProfile profile;
  final String otherName;
  final bool own;

  @override
  State<_Goal> createState() => _GoalState();
}

class _GoalState extends State<_Goal> with Acting {
  late final _goal = TextEditingController(text: widget.profile.goal);
  late final _limits = TextEditingController(text: widget.profile.limits);

  @override
  void dispose() {
    _goal.dispose();
    _limits.dispose();
    super.dispose();
  }

  Future<void> _send(Future<void> Function() job) async {
    final done = await act(job);
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final checked = context.dates.dayOf(widget.profile.checkedOn);
    return PageFrame(
      eyebrow: widget.own ? l10n.profile : widget.otherName,
      title: l10n.goalAndLimits,
      lead: widget.own
          ? l10n.goalLeadClient(firstName(widget.otherName))
          : l10n.goalLeadTrainer(firstName(widget.otherName)),
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.save,
          onPressed: busy
              ? null
              : () => _send(
                  () => widget.desk.api.put(widget.path, {
                    'goal': _goal.text.trim(),
                    'limits': _limits.text.trim(),
                  }),
                ),
        ),
        if (widget.own && !widget.profile.isEmpty)
          TextLink(
            label: l10n.removeAnswers,
            ends: true,
            onPressed: busy
                ? null
                : () => _send(() => widget.desk.api.delete(widget.path)),
          ),
      ],
      children: [
        AppTextField(
          label: l10n.goal,
          hint: l10n.goalHint,
          controller: _goal,
          maxLines: 3,
          maxLength: 200,
        ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.limits,
          hint: l10n.limitsHint,
          controller: _limits,
          maxLines: 5,
          maxLength: 500,
        ),
        const SizedBox(height: 8),
        if (checked.isNotEmpty)
          ValueRow(
            label: l10n.lastChecked,
            value: widget.profile.isOld(widget.desk.now())
                ? l10n.checkAgain(checked)
                : checked,
          ),
      ],
    );
  }
}
