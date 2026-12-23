import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/page_frame.dart';
import '../inbox/inbox.dart';
import 'account_pages.dart';
import 'goal_page.dart';
import 'settings_pages.dart';
import '../schedule/domain/session_rules.dart';

/// The person and their choices, for a client and a trainer.
class ProfileTab extends StatelessWidget {
  const ProfileTab({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final trainer = desk.membership.role == 'trainer';
    final centers = [
      for (final row in desk.person.memberships)
        if (row.status == 'active') row,
    ];
    return ListenableBuilder(
      listenable: desk.settings,
      builder: (context, _) => PageFrame(
        tab: true,
        eyebrow: trainer ? l10n.roleTrainer : l10n.roleClient,
        title: desk.person.displayName,
        lead: trainer
            ? l10n.profileLeadTrainer(desk.centerName)
            : centers.length > 1
            ? l10n.profileLeadCenters(desk.centerName)
            : desk.centerName,
        children: [
          if (centers.length > 1)
            ValueRow(
              label: l10n.yourCenters,
              value: desk.centerName,
              onTap: () => open<void>(context, SwitchCenterPage(desk: desk)),
            ),
          if (trainer) RulesRow(desk: desk),
          ValueRow(
            label: trainer ? l10n.alerts : l10n.reminders,
            value: trainer
                ? l10n.alertsLeadShort
                : (desk.settings.reminders ?? false)
                ? l10n.isOn
                : l10n.isOff,
            onTap: () => open<void>(context, AlertsPage(desk: desk)),
          ),
          ValueRow(
            label: l10n.language,
            value: languageName(l10n, desk.settings.language),
            onTap: () => open<void>(context, LanguagePage(desk: desk)),
          ),
          if (!trainer)
            ValueRow(
              label: l10n.goalAndLimits,
              value: l10n.youChooseWhoSees,
              onTap: () async {
                final name = await desk.store.read(
                  trainerKey(desk.membership.fitnessCenterId),
                );
                if (!context.mounted) return;
                await open<void>(
                  context,
                  GoalPage(desk: desk, otherName: name ?? l10n.yourTrainer),
                );
              },
            ),
          ValueRow(
            label: l10n.updates,
            value: l10n.updatesSub,
            onTap: () => open<void>(context, InboxPage(desk: desk)),
          ),
          ValueRow(
            label: l10n.privacy,
            value: l10n.dataAndDeletion,
            onTap: () => open<void>(context, PrivacyPage(desk: desk)),
          ),
          const SizedBox(height: 8),
          AccountButtons(desk: desk),
        ],
      ),
    );
  }
}

/// Edit name, change password and sign out, the same for every role.
class AccountButtons extends StatelessWidget {
  const AccountButtons({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        for (final (label, action) in [
          (l10n.editName, () => open<void>(context, EditNamePage(desk: desk))),
          if (desk.account.changePassword != null)
            (
              l10n.changePassword,
              () => open<void>(context, ChangePasswordPage(desk: desk)),
            ),
          (l10n.signOut, () => signOut(context, desk)),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CardButton(label: label, onPressed: action),
          ),
      ],
    );
  }
}

/// "12 hours, late cancel counts".
class RulesRow extends StatelessWidget {
  const RulesRow({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Quiet(
      listen: desk.changes,
      load: () => desk.api.get('/v1/session-policy'),
      builder: (context, json) {
        final rules = json == null ? null : SessionRules.fromJson(json);
        return ValueRow(
          label: l10n.sessionRules,
          value: rules == null
              ? l10n.whoCancelsWhen
              : rules.lateCounts
              ? l10n.rulesCount(rules.cutoffHours)
              : l10n.rulesFree(rules.cutoffHours),
          onTap: () => open<void>(context, SessionRulesPage(desk: desk)),
        );
      },
    );
  }
}

/// A client can train at more than one place. Nothing is shared between them.
class SwitchCenterPage extends StatelessWidget {
  const SwitchCenterPage({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      title: l10n.yourCenters,
      lead: l10n.yourCentersLead,
      children: [
        for (final row in desk.person.memberships)
          if (row.status == 'active')
            ChoiceRow(
              title: row.centerName,
              selected: row.fitnessCenterId == desk.membership.fitnessCenterId,
              onTap: () {
                Navigator.pop(context);
                desk.account.selectCenter?.call(row.fitnessCenterId);
              },
            ),
      ],
    );
  }
}
