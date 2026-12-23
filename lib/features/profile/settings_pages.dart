import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../schedule/client/fixed_week.dart';

/// The name of a language, always in that language.
String languageName(AppLocalizations l10n, String code) => switch (code) {
  'id' => 'Bahasa Indonesia',
  'en' => 'English',
  _ => l10n.systemLanguage,
};

class LanguagePage extends StatefulWidget {
  const LanguagePage({required this.desk, super.key});

  final Desk desk;

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  late String _picked = widget.desk.settings.language;

  Future<void> _save() async {
    await widget.desk.settings.setLanguage(_picked);
    // The planned alerts are written in the new language.
    widget.desk.changes.ring();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.profile,
      title: l10n.language,
      lead: l10n.languageLead,
      actions: [PrimaryButton(label: l10n.save, onPressed: _save)],
      children: [
        for (final code in const ['system', 'id', 'en'])
          ChoiceRow(
            title: languageName(l10n, code),
            selected: _picked == code,
            onTap: () => setState(() => _picked = code),
          ),
      ],
    );
  }
}

/// One of several choices. The word says which one is on.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    required this.title,
    required this.selected,
    required this.onTap,
    this.sub = '',
    super.key,
  });

  final String title;
  final String sub;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => LinkRow(
    title: title,
    sub: sub,
    selected: selected,
    trailing: selected
        ? RowNote(context.l10n.selected, color: AppColors.lime)
        : null,
    onTap: onTap,
  );
}

/// What a phone may show about the schedule. The API stores the choices, and
/// the phone keeps the one about reminders.
class AlertsPage extends StatelessWidget {
  const AlertsPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    return Loader(
      load: () => desk.api.get('/v1/notification-settings'),
      builder: (context, json, reload) => _Alerts(desk: desk, saved: json),
    );
  }
}

class _Alerts extends StatefulWidget {
  const _Alerts({required this.desk, required this.saved});

  final Desk desk;
  final Map<String, dynamic> saved;

  @override
  State<_Alerts> createState() => _AlertsState();
}

class _AlertsState extends State<_Alerts> with Acting {
  late bool _requests = widget.saved['requests'] as bool? ?? true;
  late bool _changes = widget.saved['changes'] as bool? ?? true;
  late bool _reminders = widget.desk.settings.reminders ?? false;

  bool get _isTrainer => widget.desk.membership.role == 'trainer';

  Future<void> _save() async {
    final desk = widget.desk;
    final done = await act(() async {
      await desk.api.put('/v1/notification-settings', {
        'requests': _requests,
        'changes': _changes,
        'reminders': _reminders,
      });
      if (_requests || _changes || _reminders) await desk.reminders.ask();
      if (!_isTrainer) await desk.settings.setReminders(_reminders);
    });
    desk.changes.ring();
    if (!done || !mounted) return;
    if ((_requests || _changes || _reminders) &&
        !await desk.reminders.allowed()) {
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => RemindersOffPage(desk: desk)),
      );
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.profile,
      title: l10n.alerts,
      lead: l10n.alertsLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.save, onPressed: busy ? null : _save),
      ],
      children: [
        if (_isTrainer)
          SwitchRow(
            title: l10n.alertRequests,
            sub: l10n.alertRequestsSub,
            on: _requests,
            onTap: () => setState(() => _requests = !_requests),
          ),
        SwitchRow(
          title: l10n.alertChanges,
          sub: l10n.alertChangesSub,
          on: _changes,
          onTap: () => setState(() => _changes = !_changes),
        ),
        if (!_isTrainer)
          SwitchRow(
            title: l10n.reminders,
            sub: l10n.remindersSub,
            on: _reminders,
            onTap: () => setState(() => _reminders = !_reminders),
          ),
      ],
    );
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.title,
    required this.on,
    required this.onTap,
    this.sub = '',
    super.key,
  });

  final String title;
  final String sub;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: on,
    child: LinkRow(
      title: title,
      sub: sub,
      trailing: RowNote(
        on ? context.l10n.isOn : context.l10n.isOff,
        color: on ? AppColors.lime : AppColors.muted,
      ),
      onTap: onTap,
    ),
  );
}

/// Asked once, after the first confirmed session.
class AllowRemindersPage extends StatefulWidget {
  const AllowRemindersPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<AllowRemindersPage> createState() => _AllowRemindersPageState();
}

class _AllowRemindersPageState extends State<AllowRemindersPage> with Acting {
  Future<void> _answer(bool yes) async {
    final desk = widget.desk;
    var allowed = true;
    await act(() async {
      if (yes) allowed = await desk.reminders.ask();
      await desk.settings.setReminders(yes);
    });
    desk.changes.ring();
    if (!mounted) return;
    if (allowed) return Navigator.pop(context);
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => RemindersOffPage(desk: desk)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.reminders,
      title: l10n.getReminder,
      lead: l10n.getReminderLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.turnOnReminders,
          onPressed: busy ? null : () => _answer(true),
        ),
        CardButton(
          label: l10n.notNow,
          onPressed: busy ? null : () => _answer(false),
        ),
      ],
    );
  }
}

/// The phone blocks alerts. Only the phone's settings can change that.
class RemindersOffPage extends StatelessWidget {
  const RemindersOffPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.reminders,
      title: l10n.remindersOff,
      lead: l10n.remindersOffLead,
      actions: [
        PrimaryButton(
          label: l10n.openPhoneSettings,
          onPressed: desk.reminders.openPhoneSettings,
        ),
        TextLink(
          label: l10n.backToProfile,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// When a cancel is free, and what uses a session. It is copied onto every
/// session when it is booked, so a change never touches an older one.
class SessionRules {
  const SessionRules({
    this.cutoffHours = 12,
    this.lateCounts = true,
    this.noShowCounts = true,
  });

  final int cutoffHours;
  final bool lateCounts;
  final bool noShowCounts;

  factory SessionRules.fromJson(Map<String, dynamic> json) => SessionRules(
    cutoffHours: json['cancel_cutoff_hours'] as int? ?? 12,
    lateCounts: json['late_cancel_counts'] as bool? ?? true,
    noShowCounts: json['no_show_counts'] as bool? ?? true,
  );
}

class SessionRulesPage extends StatelessWidget {
  const SessionRulesPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => Loader(
    load: () async =>
        SessionRules.fromJson(await desk.api.get('/v1/session-policy')),
    builder: (context, rules, reload) => _Rules(desk: desk, rules: rules),
  );
}

class _Rules extends StatefulWidget {
  const _Rules({required this.desk, required this.rules});

  final Desk desk;
  final SessionRules rules;

  @override
  State<_Rules> createState() => _RulesState();
}

class _RulesState extends State<_Rules> with Acting {
  late int _hours = widget.rules.cutoffHours;
  late bool _late = widget.rules.lateCounts;
  late bool _noShow = widget.rules.noShowCounts;

  Future<void> _save() async {
    final done = await act(
      () => widget.desk.api.put('/v1/session-policy', {
        'cancel_cutoff_hours': _hours,
        'late_cancel_counts': _late,
        'no_show_counts': _noShow,
      }),
    );
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = {2, 6, 12, 24, 48, _hours}.toList()..sort();
    return PageFrame(
      eyebrow: l10n.profile,
      title: l10n.sessionRules,
      lead: l10n.sessionRulesLead,
      error: error,
      actions: [
        PrimaryButton(label: l10n.saveRules, onPressed: busy ? null : _save),
        TextLink(
          label: l10n.backToProfile,
          onPressed: () => Navigator.pop(context),
        ),
      ],
      children: [
        SectionLabel(l10n.freeUntil),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [
            for (final hour in hours)
              ChoicePill(
                label: l10n.hoursShort(hour),
                selected: hour == _hours,
                onTap: () => setState(() => _hours = hour),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.hoursBefore(_hours), style: rowQuiet),
        const SizedBox(height: 16),
        ValueRow(
          label: l10n.statusLateCancel,
          value: _late ? l10n.usesOne : l10n.usesNone,
          onTap: () => setState(() => _late = !_late),
        ),
        ValueRow(
          label: l10n.statusNoShow,
          value: _noShow ? l10n.usesOne : l10n.usesNone,
          onTap: () => setState(() => _noShow = !_noShow),
        ),
      ],
    );
  }
}
