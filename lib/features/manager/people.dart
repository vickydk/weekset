import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../auth/auth_api.dart';
import '../profile/settings_pages.dart';
import 'removal.dart';

// Pages for a manager and a center account stay in English for the pilot.

class Person {
  const Person({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.branchId = '',
    this.branchName = '',
    this.trainerName = '',
    this.branchIds = const {},
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String status;
  final String branchId;
  final String branchName;
  final String trainerName;

  /// Every branch a manager covers.
  final Set<String> branchIds;

  bool get isPaused => status == 'suspended';

  factory Person.fromJson(Map<String, dynamic> json) => Person(
    id: json['user_id'] as String? ?? '',
    name: json['display_name'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: json['role'] as String? ?? '',
    status: json['status'] as String? ?? '',
    branchId: json['branch_id'] as String? ?? '',
    branchName: json['branch_name'] as String? ?? '',
    trainerName: json['trainer_name'] as String? ?? '',
    branchIds: {
      if (json['branch_id'] case final String id when id.isNotEmpty) id,
    },
  );
}

class StaffInvite {
  const StaffInvite({
    required this.email,
    required this.role,
    this.branchName = '',
  });

  final String email;
  final String role;
  final String branchName;
}

class PeopleList {
  const PeopleList({required this.people, required this.invites});

  final List<Person> people;
  final List<StaffInvite> invites;

  List<Person> trainersAt(String branchId) => [
    for (final row in people)
      if (row.role == 'trainer' &&
          !row.isPaused &&
          (branchId.isEmpty || row.branchId == branchId))
        row,
  ];

  /// The API sends a manager once for each branch. The app shows one row with
  /// every branch.
  static List<Person> _onePerManager(List<Person> rows) {
    final people = <String, Person>{};
    for (final row in rows) {
      final old = people[row.id];
      people[row.id] = old == null
          ? row
          : Person(
              id: old.id,
              name: old.name,
              email: old.email,
              role: old.role,
              status: old.status,
              branchId: old.branchId,
              branchName: '${old.branchName}, ${row.branchName}',
              trainerName: old.trainerName,
              branchIds: {...old.branchIds, ...row.branchIds},
            );
    }
    return people.values.toList();
  }

  factory PeopleList.fromJson(Map<String, dynamic> json) => PeopleList(
    people: _onePerManager([
      for (final row in rowsOf(json, 'people')) Person.fromJson(row),
    ]),
    invites: [
      for (final row in rowsOf(json, 'invites'))
        StaffInvite(
          email: row['email'] as String? ?? '',
          role: row['role'] as String? ?? '',
          branchName: row['branch_name'] as String? ?? '',
        ),
    ],
  );
}

Future<PeopleList> loadPeople(Backend api) async =>
    PeopleList.fromJson(await api.get('/v1/people'));

String roleWord(String role) => switch (role) {
  'manager' => 'Manager',
  'trainer' => 'Trainer',
  'center_admin' => 'Center account',
  _ => 'Client',
};

bool isCenter(Desk desk) => desk.membership.role == 'center_admin';

/// Everybody at the branch, or at every branch of the center.
class PeopleTab extends StatelessWidget {
  const PeopleTab({required this.desk, super.key});

  final Desk desk;

  @override
  Widget build(BuildContext context) => Loader(
    tab: true,
    listen: desk.changes,
    load: () => loadPeople(desk.api),
    builder: (context, page, reload) => PeopleView(
      place: isCenter(desk) ? desk.centerName : desk.place,
      center: isCenter(desk),
      page: page,
      onRefresh: reload,
      onPerson: (person) =>
          open<void>(context, PersonPage(desk: desk, personId: person.id)),
      onInvite: () => open<void>(context, InvitePersonPage(desk: desk)),
    ),
  );
}

class PeopleView extends StatelessWidget {
  const PeopleView({
    required this.place,
    required this.page,
    required this.onPerson,
    required this.onInvite,
    this.center = false,
    this.onRefresh,
    super.key,
  });

  final String place;
  final bool center;
  final PeopleList page;
  final ValueChanged<Person> onPerson;
  final VoidCallback onInvite;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      tab: true,
      eyebrow: place,
      title: 'People',
      lead: center
          ? 'Each row names the branch.'
          : 'Trainers and clients at this branch.',
      onRefresh: onRefresh,
      actions: [PrimaryButton(label: 'Invite', onPressed: onInvite)],
      children: [
        for (final (role, label) in const [
          ('manager', 'Managers'),
          ('trainer', 'Trainers'),
          ('client', 'Clients'),
        ])
          if (page.people.any((row) => row.role == role)) ...[
            SectionLabel(label),
            for (final person in page.people)
              if (person.role == role)
                LinkRow(
                  title: person.name,
                  sub: [
                    if (center && person.branchName.isNotEmpty)
                      person.branchName,
                    if (role == 'client')
                      person.trainerName.isEmpty
                          ? 'No trainer assigned'
                          : person.trainerName,
                    if (role == 'trainer')
                      _clients(
                        page.people
                            .where((row) => row.trainerName == person.name)
                            .length,
                      ),
                  ].join(' · '),
                  trailing: person.isPaused
                      ? const RowNote('Paused', color: AppColors.clay)
                      : null,
                  onTap: () => onPerson(person),
                ),
          ],
        if (page.invites.isNotEmpty) const SectionLabel('Invited'),
        for (final invite in page.invites)
          LinkRow(
            title: invite.email,
            sub: '${roleWord(invite.role)} · Invite not accepted',
            trailing: const RowNote('Waiting'),
          ),
      ],
    );
  }

  static String _clients(int count) =>
      count == 1 ? '1 client' : '$count clients';
}

/// One person, and what this role can change about their membership.
class PersonPage extends StatelessWidget {
  const PersonPage({required this.desk, required this.personId, super.key});

  final Desk desk;
  final String personId;

  @override
  Widget build(BuildContext context) => Loader(
    listen: desk.changes,
    load: () => loadPeople(desk.api),
    builder: (context, page, reload) {
      for (final row in page.people) {
        if (row.id == personId) {
          return _PersonView(desk: desk, person: row, page: page);
        }
      }
      return const PageFrame(
        title: 'Not here anymore',
        lead: 'This person left or moved to another branch.',
      );
    },
  );
}

class _PersonView extends StatefulWidget {
  const _PersonView({
    required this.desk,
    required this.person,
    required this.page,
  });

  final Desk desk;
  final Person person;
  final PeopleList page;

  @override
  State<_PersonView> createState() => _PersonViewState();
}

class _PersonViewState extends State<_PersonView> with Acting {
  Desk get _desk => widget.desk;
  Person get _person => widget.person;

  Future<void> _restore() async {
    await act(() => _desk.api.post('/v1/people/${_person.id}/restore'));
    _desk.changes.ring();
  }

  Future<void> _remove() async {
    final gone = await open<bool>(
      context,
      _person.role == 'trainer'
          ? RemoveTrainerPage(desk: _desk, person: _person, page: widget.page)
          : PausePage(desk: _desk, person: _person, removing: true),
    );
    if (gone == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final person = _person;
    final manages = person.role == 'manager';
    final canChange =
        person.role != 'center_admin' &&
        (isCenter(_desk) || !manages) &&
        person.id != _desk.person.id;
    return PageFrame(
      eyebrow: isCenter(_desk) ? _desk.centerName : _desk.place,
      title: person.name,
      lead: person.email,
      error: error,
      actions: [
        if (canChange) ...[
          if (person.role == 'client')
            PrimaryButton(
              label: person.trainerName.isEmpty ? 'Assign' : 'Change trainer',
              onPressed: () => open<void>(
                context,
                AssignTrainerPage(
                  desk: _desk,
                  person: person,
                  trainers: widget.page.trainersAt(person.branchId),
                ),
              ),
            ),
          if (manages)
            PrimaryButton(
              label: 'Branches',
              onPressed: () => open<void>(
                context,
                ManagerBranchesPage(desk: _desk, person: person),
              ),
            ),
          CardButton(
            label: person.isPaused ? 'Restore' : 'Suspend',
            onPressed: busy
                ? null
                : person.isPaused
                ? _restore
                : () => open<bool>(
                    context,
                    PausePage(desk: _desk, person: person),
                  ),
          ),
          TextLink(label: 'Remove', ends: true, onPressed: _remove),
        ],
      ],
      children: [
        ValueRow(
          label: [
            roleWord(person.role),
            if (person.branchName.isNotEmpty) person.branchName,
          ].join(' · '),
          value: person.isPaused ? 'Paused' : 'Active',
        ),
        if (person.role == 'client')
          ValueRow(
            label: 'Trainer',
            value: person.trainerName.isEmpty
                ? 'No trainer assigned'
                : person.trainerName,
          ),
        const Text(
          'Remove keeps the session records. The name and the email stay '
          'theirs.',
          style: rowQuiet,
        ),
      ],
    );
  }
}

/// Pauses or removes a membership. The account itself stays.
class PausePage extends StatefulWidget {
  const PausePage({
    required this.desk,
    required this.person,
    this.removing = false,
    super.key,
  });

  final Desk desk;
  final Person person;
  final bool removing;

  @override
  State<PausePage> createState() => _PausePageState();
}

class _PausePageState extends State<PausePage> with Acting {
  bool _hasSessions = false;

  Future<void> _go() async {
    final path = '/v1/people/${widget.person.id}';
    final done = await act(() async {
      try {
        widget.removing
            ? await widget.desk.api.delete(path)
            : await widget.desk.api.post('$path/suspend');
      } on AuthException catch (err) {
        _hasSessions = err.code == 'has_sessions';
        rethrow;
      }
    });
    widget.desk.changes.ring();
    if (!mounted) return;
    if (done) return Navigator.pop(context, true);
    if (_hasSessions) {
      refuse('This person still has sessions. Cancel or move them first.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.person.name;
    final center = widget.desk.centerName;
    return PageFrame(
      eyebrow: center,
      title: widget.removing ? 'Remove $name?' : 'Pause $name?',
      lead: widget.removing
          ? 'The membership at $center ends. The account and the session '
                'records stay.'
          : 'The account stays. Access to $center stops until you restore it. '
                'Other centers stay open.',
      error: error,
      actions: [
        PrimaryButton(
          label: widget.removing ? 'Remove from $center' : 'Pause membership',
          onPressed: busy ? null : _go,
        ),
        CardButton(label: 'Cancel', onPressed: () => Navigator.pop(context)),
      ],
    );
  }
}

/// One trainer for a client at this branch.
class AssignTrainerPage extends StatefulWidget {
  const AssignTrainerPage({
    required this.desk,
    required this.person,
    required this.trainers,
    super.key,
  });

  final Desk desk;
  final Person person;
  final List<Person> trainers;

  @override
  State<AssignTrainerPage> createState() => _AssignTrainerPageState();
}

class _AssignTrainerPageState extends State<AssignTrainerPage> with Acting {
  Person? _picked;

  Future<void> _save(Person trainer) async {
    final done = await act(
      () => widget.desk.api.post('/v1/assignments', {
        'client_user_id': widget.person.id,
        'trainer_user_id': trainer.id,
      }),
    );
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final picked = _picked;
    return PageFrame(
      eyebrow: widget.desk.centerName,
      title: widget.person.name,
      lead: widget.trainers.isEmpty
          ? 'There is no trainer at this branch yet.'
          : 'One trainer at this center.',
      error: error,
      actions: [
        if (widget.trainers.isNotEmpty)
          PrimaryButton(
            label: picked == null
                ? 'Choose a trainer'
                : 'Assign ${picked.name}',
            onPressed: busy || picked == null ? null : () => _save(picked),
          ),
      ],
      children: [
        for (final trainer in widget.trainers)
          ChoiceRow(
            title: trainer.name,
            sub: trainer.branchName.isEmpty
                ? 'Trainer'
                : 'Trainer at ${trainer.branchName}',
            selected: identical(trainer, picked),
            onTap: () => setState(() => _picked = trainer),
          ),
      ],
    );
  }
}

/// Which branches a manager covers.
class ManagerBranchesPage extends StatefulWidget {
  const ManagerBranchesPage({
    required this.desk,
    required this.person,
    super.key,
  });

  final Desk desk;
  final Person person;

  @override
  State<ManagerBranchesPage> createState() => _ManagerBranchesPageState();
}

class _ManagerBranchesPageState extends State<ManagerBranchesPage> with Acting {
  late final _picked = {...widget.person.branchIds};

  Future<void> _save() async {
    if (_picked.isEmpty) return refuse('Choose at least one branch.');
    final done = await act(
      () => widget.desk.api.patch('/v1/people/${widget.person.id}', {
        'branch_ids': _picked.toList(),
      }),
    );
    widget.desk.changes.ring();
    if (done && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    eyebrow: widget.desk.centerName,
    title: widget.person.name,
    lead: 'Choose the branches this manager covers.',
    error: error,
    actions: [
      PrimaryButton(label: 'Save branches', onPressed: busy ? null : _save),
    ],
    children: [
      for (final branch in widget.desk.membership.branches)
        ChoiceRow(
          title: branch.name,
          selected: _picked.contains(branch.id),
          onTap: () => setState(
            () => _picked.contains(branch.id)
                ? _picked.remove(branch.id)
                : _picked.add(branch.id),
          ),
        ),
    ],
  );
}

/// Makes a code for a person who already registered. The center grants the
/// role. Nobody chooses their own.
class InvitePersonPage extends StatefulWidget {
  const InvitePersonPage({
    required this.desk,
    this.role = 'trainer',
    super.key,
  });

  final Desk desk;
  final String role;

  @override
  State<InvitePersonPage> createState() => _InvitePersonPageState();
}

class _InvitePersonPageState extends State<InvitePersonPage> with Acting {
  final _email = TextEditingController();
  late String _role = widget.role;
  late final _branches = <String>{_firstBranch}..remove('');

  String get _firstBranch {
    final current = widget.desk.membership.branches;
    return current.isEmpty ? '' : current.first.id;
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_email.text.contains('@')) return refuse(context.l10n.checkEmail);
    if (isCenter(widget.desk) && _branches.isEmpty) {
      return refuse('Choose a branch.');
    }
    var code = '';
    final done = await act(() async {
      final json = await widget.desk.api.post('/v1/invites', {
        'email': _email.text.trim(),
        'role': _role,
        if (_role == 'manager')
          'branch_ids': _branches.toList()
        else
          'branch_id': _branches.isEmpty ? '' : _branches.first,
      });
      code = json['code'] as String? ?? '';
    });
    widget.desk.changes.ring();
    if (!done || !mounted) return;
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => CodeReadyPage(code: code)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final center = isCenter(widget.desk);
    return PageFrame(
      eyebrow: center ? widget.desk.centerName : widget.desk.place,
      title: 'Invite',
      lead: center
          ? 'Pick the role and the branch. The person registers first.'
          : 'This branch only. The person registers first.',
      error: error,
      actions: [
        PrimaryButton(label: 'Create code', onPressed: busy ? null : _send),
      ],
      children: [
        for (final (role, label) in [
          if (center) ('manager', 'Manager'),
          ('trainer', 'Trainer'),
          ('client', 'Client'),
        ])
          ChoiceRow(
            title: label,
            selected: _role == role,
            onTap: () => setState(() {
              _role = role;
              if (role != 'manager' && _branches.length > 1) {
                final first = _branches.first;
                _branches
                  ..clear()
                  ..add(first);
              }
            }),
          ),
        if (center) ...[
          const SectionLabel('Branch'),
          for (final branch in widget.desk.membership.branches)
            ChoiceRow(
              title: branch.name,
              selected: _branches.contains(branch.id),
              onTap: () => setState(() {
                if (_role != 'manager') _branches.clear();
                _branches.contains(branch.id)
                    ? _branches.remove(branch.id)
                    : _branches.add(branch.id);
              }),
            ),
        ],
        const SizedBox(height: 8),
        AppTextField(
          label: 'Email',
          hint: 'jon@harbor.club',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
        ),
      ],
    );
  }
}

class CodeReadyPage extends StatelessWidget {
  const CodeReadyPage({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: 'Code ready',
    lead: 'It is shown once. It expires in 7 days.',
    actions: [
      PrimaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
    ],
    children: [CardSurface(child: SelectableText(code, style: rowTitle))],
  );
}
