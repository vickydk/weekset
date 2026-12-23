import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/primary_button.dart';
import '../profile/settings_pages.dart';
import 'people.dart';

/// A client who still has a trainer that leaves.
class LeavingClient {
  const LeavingClient({
    required this.id,
    required this.name,
    this.sessions = 0,
    this.fixedWeeks = 0,
  });

  final String id;
  final String name;
  final int sessions;
  final int fixedWeeks;
}

/// Everything that needs a decision before a trainer leaves.
class RemovalCheck {
  const RemovalCheck({
    this.clients = const [],
    this.sessions = 0,
    this.covers = 0,
  });

  final List<LeavingClient> clients;
  final int sessions;
  final int covers;

  factory RemovalCheck.fromJson(Map<String, dynamic> json) => RemovalCheck(
    sessions: rowsOf(json, 'sessions').length,
    covers: rowsOf(json, 'covers').length,
    clients: [
      for (final row in rowsOf(json, 'clients'))
        LeavingClient(
          id: row['user_id'] as String? ?? '',
          name: row['display_name'] as String? ?? '',
          sessions: row['sessions'] as int? ?? 0,
          fixedWeeks: row['fixed_weeks'] as int? ?? 0,
        ),
    ],
  );
}

class RemoveTrainerPage extends StatelessWidget {
  const RemoveTrainerPage({
    required this.desk,
    required this.person,
    required this.page,
    super.key,
  });

  final Desk desk;
  final Person person;
  final PeopleList page;

  @override
  Widget build(BuildContext context) => Loader(
    load: () async => RemovalCheck.fromJson(
      await desk.api.get('/v1/people/${person.id}/removal-check'),
    ),
    builder: (context, check, reload) => RemovalView(
      place: desk.place,
      name: person.name,
      check: check,
      trainers: [
        for (final row in page.trainersAt(person.branchId))
          if (row.id != person.id) row,
      ],
      onRemove: (choices) async {
        await desk.api.post('/v1/people/${person.id}/offboard', {
          'clients': [
            for (final row in choices.entries)
              {
                'client_user_id': row.key,
                'action': row.value == null ? 'cancel' : 'assign',
                'trainer_user_id': row.value?.id ?? '',
              },
          ],
        });
        desk.changes.ring();
      },
      onChanged: reload,
    ),
  );
}

/// A trainer leaves only after every client has a decision.
class RemovalView extends StatefulWidget {
  const RemovalView({
    required this.place,
    required this.name,
    required this.check,
    required this.trainers,
    required this.onRemove,
    this.onChanged,
    super.key,
  });

  final String place;
  final String name;
  final RemovalCheck check;
  final List<Person> trainers;

  /// A client without a trainer in the map has their sessions cancelled.
  final Future<void> Function(Map<String, Person?> choices) onRemove;
  final VoidCallback? onChanged;

  @override
  State<RemovalView> createState() => _RemovalViewState();
}

class _RemovalViewState extends State<RemovalView> with Acting {
  final _choices = <String, Person?>{};

  Future<void> _choose(LeavingClient client) async {
    final next = await open<(Person?,)>(
      context,
      _ChooseForClient(client: client, trainers: widget.trainers),
    );
    if (next != null && mounted) {
      setState(() => _choices[client.id] = next.$1);
    }
  }

  Future<void> _remove() async {
    final done = await act(() => widget.onRemove(_choices));
    if (!mounted) return;
    done ? Navigator.pop(context, true) : widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final check = widget.check;
    final open = [
      for (final row in check.clients)
        if (!_choices.containsKey(row.id)) row,
    ];
    final ready = open.isEmpty;
    return PageFrame(
      eyebrow: widget.place,
      title: 'Before ${widget.name} leaves',
      lead: check.clients.isEmpty
          ? 'No client and no session waits for a decision.'
          : ready
          ? 'Every client has a decision.'
          : '${_count(check.sessions, 'session')} and '
                '${_count(check.clients.length, 'client')} need a decision.',
      error: error,
      actions: [
        PrimaryButton(
          label: 'Remove trainer',
          onPressed: ready && !busy ? _remove : null,
        ),
      ],
      children: [
        for (final client in check.clients)
          LinkRow(
            title: client.name,
            sub:
                '${_count(client.sessions, 'session')}. '
                '${_said(client)}',
            trailing: RowNote(
              _choices.containsKey(client.id) ? 'Change' : 'Choose',
              color: AppColors.lime,
            ),
            onTap: busy ? null : () => _choose(client),
          ),
        if (check.covers > 0)
          Text(
            '${_count(check.covers, 'cover session')} go back to the usual '
            'trainer.',
            style: rowQuiet,
          ),
        const SizedBox(height: 8),
        Text(
          ready
              ? 'Past sessions stay in the history.'
              : 'You can remove this trainer after every choice.',
          style: rowQuiet,
        ),
      ],
    );
  }

  String _said(LeavingClient client) {
    if (!_choices.containsKey(client.id)) return 'Choose a trainer';
    final trainer = _choices[client.id];
    return trainer == null
        ? 'Sessions are cancelled'
        : 'Now with ${trainer.name}';
  }

  static String _count(int count, String word) =>
      '$count $word${count == 1 ? '' : 's'}';
}

class _ChooseForClient extends StatelessWidget {
  const _ChooseForClient({required this.client, required this.trainers});

  final LeavingClient client;
  final List<Person> trainers;

  @override
  Widget build(BuildContext context) => PageFrame(
    title: client.name,
    lead:
        'The new trainer takes the client and every coming session. A session '
        'that does not fit stops the removal, and nothing changes.',
    children: [
      for (final trainer in trainers)
        ChoiceRow(
          title: trainer.name,
          sub: 'Trainer at ${trainer.branchName}',
          selected: false,
          onTap: () => Navigator.pop<(Person?,)>(context, (trainer,)),
        ),
      LinkRow(
        title: 'Cancel the sessions',
        sub: 'The client keeps the membership and has no trainer.',
        onTap: () => Navigator.pop<(Person?,)>(context, (null,)),
      ),
    ],
  );
}
