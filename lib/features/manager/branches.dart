import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/network/backend.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/auth_api.dart';
import '../profile/profile_tab.dart';
import '../profile/settings_pages.dart';
import 'people.dart';

/// The manager's branch, and the account of the manager.
class BranchTab extends StatelessWidget {
  const BranchTab({required this.desk, required this.branchId, super.key});

  final Desk desk;
  final String? branchId;

  @override
  Widget build(BuildContext context) {
    final branches = desk.membership.branches;
    return PageFrame(
      tab: true,
      eyebrow: desk.centerName,
      title: 'Branch',
      lead: branches.length > 1
          ? 'You stay in ${desk.centerName}. The week reloads.'
          : '',
      children: [
        for (final branch in branches)
          ChoiceRow(
            title: branch.name,
            sub: branch.id == branchId ? 'Current' : 'Also yours',
            selected: branch.id == branchId,
            onTap: () => desk.account.selectBranch?.call(branch.id),
          ),
        const SectionLabel('Your account'),
        ValueRow(label: desk.person.email, value: desk.person.displayName),
        ValueRow(
          label: 'Language',
          value: 'Dates and sign-in pages',
          onTap: () => open<void>(context, LanguagePage(desk: desk)),
        ),
        AccountButtons(desk: desk),
      ],
    );
  }
}

/// Every branch of the center.
class BranchesTab extends StatelessWidget {
  const BranchesTab({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => Loader(
    tab: true,
    listen: desk.changes,
    load: () => loadPeople(desk.api),
    builder: (context, page, reload) {
      List<Person> managers(String branch) => [
        for (final row in page.people)
          if (row.role == 'manager' && row.branchIds.contains(branch)) row,
      ];
      return PageFrame(
        tab: true,
        eyebrow: desk.centerName,
        title: 'Branches',
        lead: 'Add a branch, then invite a manager onto it.',
        onRefresh: reload,
        actions: [
          PrimaryButton(
            label: 'Add branch',
            onPressed: () => open<void>(context, EditBranchPage(desk: desk)),
          ),
        ],
        children: [
          for (final branch in desk.membership.branches)
            LinkRow(
              title: branch.name,
              sub: switch (managers(branch.id).length) {
                0 => 'No manager on this branch',
                1 => '1 manager',
                final count => '$count managers',
              },
              onTap: () => open<void>(
                context,
                EditBranchPage(
                  desk: desk,
                  branch: branch,
                  managers: managers(branch.id),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// A new branch, or a new name for one.
class EditBranchPage extends StatefulWidget {
  const EditBranchPage({
    required this.desk,
    this.branch,
    this.managers = const [],
    super.key,
  });

  final Desk desk;
  final BranchName? branch;
  final List<Person> managers;

  @override
  State<EditBranchPage> createState() => _EditBranchPageState();
}

class _EditBranchPageState extends State<EditBranchPage> with Acting {
  late final _name = TextEditingController(text: widget.branch?.name ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return refuse('Enter the branch name.');
    final branch = widget.branch;
    final done = await act(() async {
      branch == null
          ? await widget.desk.api.post('/v1/branches', {'name': name})
          : await widget.desk.api.patch('/v1/branches/${branch.id}', {
              'name': name,
            });
      await widget.desk.account.reload?.call();
    });
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final branch = widget.branch;
    return PageFrame(
      eyebrow: widget.desk.centerName,
      title: branch?.name ?? 'New branch',
      lead: branch == null
          ? 'Managers are invited onto a branch. They do not create one.'
          : '',
      error: error,
      actions: [
        PrimaryButton(
          label: branch == null ? 'Save branch' : 'Save name',
          onPressed: busy ? null : _save,
        ),
      ],
      children: [
        AppTextField(
          label: 'Branch name',
          hint: 'Riverside',
          controller: _name,
          maxLength: 80,
        ),
        if (widget.managers.isNotEmpty) const SectionLabel('Managers'),
        for (final manager in widget.managers)
          LinkRow(
            title: manager.name,
            sub: manager.branchName,
            onTap: () => open<void>(
              context,
              PersonPage(desk: widget.desk, personId: manager.id),
            ),
          ),
      ],
    );
  }
}

/// The center itself, and the account that owns it.
class CenterTab extends StatelessWidget {
  const CenterTab({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => PageFrame(
    tab: true,
    eyebrow: 'Center',
    title: desk.centerName,
    lead:
        'The name and the timezone can be edited. A code is made for each '
        'invite.',
    children: [
      CardButton(
        label: 'Edit center',
        onPressed: () => open<void>(context, EditCenterPage(desk: desk)),
      ),
      const SectionLabel('Your account'),
      ValueRow(label: desk.person.email, value: desk.person.displayName),
      ValueRow(
        label: 'Language',
        value: 'Dates and sign-in pages',
        onTap: () => open<void>(context, LanguagePage(desk: desk)),
      ),
      AccountButtons(desk: desk),
    ],
  );
}

class EditCenterPage extends StatefulWidget {
  const EditCenterPage({required this.desk, super.key});

  final Desk desk;

  @override
  State<EditCenterPage> createState() => _EditCenterPageState();
}

class _EditCenterPageState extends State<EditCenterPage> with Acting {
  late final _name = TextEditingController(text: widget.desk.centerName);
  final _timezone = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _timezone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final timezone = _timezone.text.trim();
    if (name.isEmpty) return refuse('Enter the center name.');
    final done = await act(() async {
      await widget.desk.api.patch('/v1/fitness-centers', {
        'name': name,
        if (timezone.isNotEmpty) 'timezone': timezone,
      });
      await widget.desk.account.reload?.call();
    });
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    eyebrow: widget.desk.centerName,
    title: 'Edit center',
    error: error,
    actions: [PrimaryButton(label: 'Save', onPressed: busy ? null : _save)],
    children: [
      AppTextField(
        label: 'Center name',
        hint: 'Harbor Club',
        controller: _name,
        maxLength: 80,
      ),
      const SizedBox(height: 8),
      AppTextField(
        label: 'Timezone (empty keeps it)',
        hint: 'Asia/Jakarta',
        controller: _timezone,
      ),
    ],
  );
}
