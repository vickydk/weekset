import 'package:flutter/material.dart';

import '../core/desk.dart';
import '../core/format/dates.dart';
import '../core/network/backend.dart';
import '../core/storage/app_settings.dart';
import '../core/storage/local_store.dart';
import '../features/auth/auth_api.dart';
import '../features/schedule/domain/booking.dart';

/// Wednesday 23 December 2026, 09:00. Every sample happens around it.
final sampleNow = DateTime(2026, 12, 23, 9);

/// An API without a network, for the catalogue and the tests. It knows one
/// club: Maya trains with Alex at Harbor Club.
class SampleClub extends Backend {
  SampleClub({this.answers = const {}});

  /// Replaces one answer. The key is "GET /v1/home", without a query. A value
  /// that is an [Exception] is thrown.
  final Map<String, Object> answers;

  /// What the page asked for, in order.
  final calls = <(String call, Object? body)>[];

  List<String> get writes => [
    for (final (call, _) in calls)
      if (!call.startsWith('GET')) call,
  ];

  Object? bodyOf(String call) =>
      calls.lastWhere((row) => row.$1.startsWith(call)).$2;

  @override
  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Object? body,
  ]) async {
    calls.add(('$method $path', body));
    final call = '$method ${path.split('?').first}';
    final answer = answers[call] ?? _answer(call, path);
    if (answer is Exception) throw answer;
    return (answer as Map).cast<String, dynamic>();
  }

  Object _answer(String call, String path) {
    if (call == 'GET /v1/solo-plans') {
      return soloJson(
        date: Uri.parse(path).queryParameters['date'] ?? '2026-12-23',
      );
    }
    final id = call.split('/').elementAtOrNull(3) ?? '';
    if (call.startsWith('GET /v1/bookings/') && call.split('/').length == 4) {
      return sampleBookings.firstWhere(
        (row) => row['id'] == id,
        orElse: () => sampleBookings.first,
      );
    }
    for (final MapEntry(:key, :value) in _club.entries) {
      if (RegExp('^$key\$').hasMatch(call)) return value;
    }
    return const <String, Object>{};
  }
}

String _at(int day, int hour, [int month = 12]) =>
    stamp(DateTime(month == 1 ? 2027 : 2026, month, day, hour));

/// One booking as the API sends it.
Map<String, Object?> bookingJson(
  String id, {
  required int day,
  int hour = 7,
  String status = 'confirmed',
  String client = 'Maya Chen',
  String trainer = 'Alex Rivera',
  Map<String, Object?> more = const {},
}) => {
  'id': id,
  'starts_at': _at(day, hour),
  'ends_at': _at(day, hour + 1),
  'status': status,
  'client_name': client,
  'trainer_name': trainer,
  'client_user_id': client == 'Maya Chen' ? 'maya' : client,
  'trainer_user_id': 'alex',
  'cancel_cutoff_hours': 12,
  ...more,
};

Booking sampleBooking(
  String id, {
  required int day,
  int hour = 7,
  String status = 'confirmed',
  String client = 'Maya Chen',
  String trainer = 'Alex Rivera',
  Map<String, Object?> more = const {},
}) => Booking.fromJson(
  bookingJson(
    id,
    day: day,
    hour: hour,
    status: status,
    client: client,
    trainer: trainer,
    more: more,
  ),
);

final sampleMove = {
  'pending_move': {
    'starts_at': _at(25, 18),
    'ends_at': _at(25, 19),
    'expires_at': _at(25, 7),
    'asked_in_time': true,
  },
};

/// Asked after the cancel limit, for the session of today at 18:00.
final sampleLateMove = {
  'pending_move': {
    'starts_at': _at(25, 18),
    'ends_at': _at(25, 19),
    'expires_at': _at(23, 18),
    'asked_in_time': false,
  },
};

const sampleCover = {
  'cover': true,
  'cover_for_name': 'Alex Rivera',
  'cover_consent': null,
};

final sampleBookings = [
  bookingJson(
    'done',
    day: 21,
    status: 'completed',
    more: {'has_log': true, 'counts_session': true},
  ),
  bookingJson('now', day: 23),
  bookingJson('friday', day: 25, more: {'series_id': 'week'}),
  bookingJson(
    'asked',
    day: 24,
    hour: 18,
    client: 'Jordan Lee',
    status: 'requested',
  ),
];

Map<String, Object> soloJson({
  String date = '2026-12-23',
  bool logged = false,
}) => {
  'id': 'solo',
  'plan_date': date,
  'logged': logged,
  'items': const [
    {
      'slug': 'squat',
      'name': 'squat',
      'sets': 4,
      'reps': 8,
      'rest_seconds': 90,
    },
    {
      'slug': 'push-up',
      'name': 'push-up',
      'sets': 3,
      'reps': 10,
      'rest_seconds': 60,
    },
    {
      'slug': 'plank',
      'name': 'plank',
      'sets': 3,
      'reps': 40,
      'rest_seconds': 45,
    },
  ],
};

Map<String, Object> _set(String load, int reps, {bool done = false}) => {
  'load': load,
  'reps': reps,
  'unit': 'kg',
  'done': done,
};

final sampleLog = {
  'booking_id': 'done',
  'note': 'Hinge slower on the way down.',
  'updated_at': _at(21, 9),
  'exercises': [
    {
      'name': 'Back squat',
      'sets': [_set('52.5', 6), _set('52.5', 6), _set('52.5', 6)],
    },
    {
      'name': 'Hip hinge',
      'sets': [_set('40', 8), _set('40', 8)],
    },
  ],
};

/// A draft copied from the last session.
final sampleLogDraft = {
  ...sampleLog,
  'note': '',
  'updated_at': '',
  'source': 'last_session',
  'ask_limits': false,
  'last_loads': const [
    {'name': 'Back squat', 'load': '50', 'reps': 6},
    {'name': 'Hip hinge', 'load': '40', 'reps': 8},
  ],
};

const sampleProfile = {
  'goal': 'Squat 60 kg by April',
  'limits': 'Left knee, no deep lunges',
  'checked_on': '2026-12-14',
  'shared': true,
};

Map<String, Object> balanceJson(int left, {bool started = true}) => {
  'started': started,
  'left': left,
  'valid_until': started ? '2027-03-31' : '',
  'entries': [
    if (started) ...[
      {
        'id': 'e3',
        'delta': -1,
        'reason': 'completed',
        'left': left,
        'session_starts_at': _at(21, 7),
        'created_at': _at(21, 8),
      },
      {
        'id': 'e2',
        'delta': 1,
        'reason': 'waived',
        'left': left + 1,
        'actor_name': 'Alex Rivera',
        'created_at': _at(18, 8),
      },
      {
        'id': 'e1',
        'delta': left,
        'reason': 'opening',
        'left': left,
        'actor_name': 'Alex Rivera',
        'created_at': _at(14, 8),
      },
    ],
  ],
};

const _progress = {
  'exercises': [
    {
      'exercise_key': 'back-squat',
      'name': 'back squat',
      'sessions': 4,
      'last_load': '50',
      'best_load': '50',
      'last_date': '2026-12-21',
    },
    {
      'exercise_key': 'hip-hinge',
      'name': 'hip hinge',
      'sessions': 2,
      'last_load': '40',
      'best_load': '40',
      'last_date': '2026-12-21',
    },
  ],
};

const sampleTrend = {
  'exercise_key': 'back-squat',
  'name': 'back squat',
  'sessions': 4,
  'last_load': '50',
  'best_load': '50',
  'last_date': '2026-12-21',
  'points': [
    {'date': '2026-11-23', 'load': '40', 'reps': 6},
    {'date': '2026-12-07', 'load': '42.5', 'reps': 6},
    {'date': '2026-12-14', 'load': '45', 'reps': 6, 'solo': true},
    {'date': '2026-12-21', 'load': '50', 'reps': 6},
  ],
};

Map<String, Object> _notice(String id, String kind, [String booking = '']) => {
  'id': id,
  'kind': kind,
  'booking_id': booking,
  'client_user_id': 'maya',
  'read': id == 'n3',
  'created_at': _at(22, 18),
};

const samplePeople = {
  'people': [
    {
      'user_id': 'lee',
      'display_name': 'Lee Park',
      'email': 'lee@harbor.club',
      'role': 'manager',
      'status': 'active',
      'branch_id': 'downtown',
      'branch_name': 'Downtown',
    },
    {
      'user_id': 'lee',
      'display_name': 'Lee Park',
      'email': 'lee@harbor.club',
      'role': 'manager',
      'status': 'active',
      'branch_id': 'riverside',
      'branch_name': 'Riverside',
    },
    {
      'user_id': 'alex',
      'display_name': 'Alex Rivera',
      'email': 'alex@harbor.club',
      'role': 'trainer',
      'status': 'active',
      'branch_id': 'downtown',
      'branch_name': 'Downtown',
    },
    {
      'user_id': 'jon',
      'display_name': 'Jon Park',
      'email': 'jon@harbor.club',
      'role': 'trainer',
      'status': 'active',
      'branch_id': 'downtown',
      'branch_name': 'Downtown',
    },
    {
      'user_id': 'maya',
      'display_name': 'Maya Chen',
      'email': 'maya@harbor.club',
      'role': 'client',
      'status': 'active',
      'branch_id': 'downtown',
      'branch_name': 'Downtown',
      'trainer_name': 'Alex Rivera',
    },
    {
      'user_id': 'ruby',
      'display_name': 'Ruby Tan',
      'email': 'ruby@harbor.club',
      'role': 'client',
      'status': 'active',
      'branch_id': 'downtown',
      'branch_name': 'Downtown',
      'trainer_name': '',
    },
  ],
  'invites': [
    {'email': 'omar@harbor.club', 'role': 'client', 'branch_name': 'Downtown'},
  ],
};

Map<String, int> _totals(int done, int cancelled, int late, int missed) => {
  'completed': done,
  'cancelled': cancelled,
  'late_cancelled': late,
  'no_show': missed,
};

final _club = <String, Object>{
  'GET /v1/home': {
    'sessions': [
      {...bookingJson('now', day: 23), 'coming': true},
      bookingJson('later', day: 23, hour: 18, client: 'Sam Okonkwo'),
    ],
    'solo': {
      'count': 3,
      'first': 'squat',
      'plan_id': 'solo',
      'finished': false,
    },
  },
  'GET /v1/bookings': {'bookings': sampleBookings},
  'POST /v1/bookings': bookingJson('new', day: 24, status: 'requested'),
  'GET /v1/bookings/[^/]+/cancel-preview': {
    'late': false,
    'counts': false,
    'cancel_cutoff_hours': 12,
  },
  'POST /v1/bookings/[^/]+/cancel': bookingJson(
    'friday',
    day: 25,
    status: 'cancelled',
  ),
  'GET /v1/bookings/[^/]+/log': sampleLog,
  'PUT /v1/bookings/[^/]+/log': sampleLog,
  'GET /v1/bookings/[^/]+/log-draft': sampleLogDraft,
  'GET /v1/bookings/[^/]+/training-profile': sampleProfile,
  'GET /v1/bookings/[^/]+/free-trainers': {
    'trainers': [
      {'user_id': 'sam', 'display_name': 'Sam Lee'},
      {'user_id': 'jon', 'display_name': 'Jon Park'},
    ],
  },
  'POST /v1/bookings/[^/]+/(confirm|coming|no-show|waive|move)': bookingJson(
    'friday',
    day: 25,
  ),
  'POST /v1/booking-series': {
    'id': 'week',
    'booked': 22,
    'conflicts': [
      {
        'starts_at': _at(6, 7, 1),
        'ends_at': _at(6, 8, 1),
        'reason': 'already_booked',
      },
      {
        'starts_at': _at(15, 7, 1),
        'ends_at': _at(15, 8, 1),
        'reason': 'closed',
      },
    ],
  },
  'GET /v1/availability': {
    'windows': [
      for (final (day, hour) in const [(23, 18), (24, 7), (24, 8), (26, 8)])
        {'starts_at': _at(day, hour), 'ends_at': _at(day, hour + 1)},
    ],
    'closed': [
      {'id': 'c1', 'starts_at': _at(23, 10), 'ends_at': _at(23, 11)},
    ],
    'template': [
      for (var day = 1; day <= 5; day++) ...[
        {'weekday': day, 'local_start': '07:00', 'local_end': '08:00'},
        {'weekday': day, 'local_start': '08:00', 'local_end': '09:00'},
        {'weekday': day, 'local_start': '18:00', 'local_end': '19:00'},
      ],
    ],
  },
  'GET /v1/history': {
    'bookings': [
      bookingJson(
        'done',
        day: 21,
        status: 'completed',
        more: {'has_log': true},
      ),
      bookingJson('missed', day: 18, status: 'no_show'),
    ],
    'next_before': '',
  },
  'GET /v1/timetable': {
    'sessions': [
      bookingJson('t1', day: 23, hour: 18),
      bookingJson(
        't2',
        day: 23,
        hour: 19,
        trainer: 'Sam Lee',
        client: 'Jordan Lee',
        more: sampleCover,
      ),
    ],
  },
  'GET /v1/session-policy': {
    'cancel_cutoff_hours': 12,
    'late_cancel_counts': true,
    'no_show_counts': true,
  },
  'GET /v1/balance': balanceJson(6),
  'GET /v1/clients/[^/]+/balance': balanceJson(6),
  'GET /v1/clients': {
    'clients': [
      {
        'id': 'maya',
        'name': 'Maya Chen',
        'next_session': bookingJson('friday', day: 25),
      },
      {'id': 'jordan', 'name': 'Jordan Lee', 'next_session': null},
    ],
  },
  'GET /v1/clients/[^/]+': {
    'id': 'maya',
    'name': 'Maya Chen',
    'recent': [
      bookingJson(
        'done',
        day: 21,
        status: 'completed',
        more: {'has_log': true},
      ),
    ],
  },
  'GET /v1/(clients/[^/]+/)?progress': _progress,
  'GET /v1/(clients/[^/]+/)?progress/[^/]+': sampleTrend,
  'GET /v1/(clients/[^/]+/)?training-profile': sampleProfile,
  'GET /v1/client-invites': {
    'invites': [
      {'id': 'i1', 'client_name': 'Nina Hart', 'expires_at': _at(28, 9)},
      {'id': 'i2', 'client_name': 'Omar Diaz', 'expires_at': _at(24, 9)},
    ],
  },
  'POST /v1/client-invites': {
    'client_name': 'Nina Hart',
    'token': '0123456789abcdef0123456789abcdef',
    'link': 'https://links.example/join?token=0123456789abcdef0123456789abcdef',
  },
  'GET /v1/solo-plans/upcoming': {
    'plans': [soloJson()],
  },
  'GET /v1/solo-plans/[^/]+/log': {
    'note': '',
    'exercises': [
      {
        'name': 'squat',
        'sets': [for (var i = 0; i < 3; i++) _set('0', 8, done: true)],
      },
      {
        'name': 'lunge',
        'sets': [for (var i = 0; i < 3; i++) _set('0', 8)],
      },
    ],
  },
  'GET /v1/exercises': {
    'exercises': [
      for (final (slug, name) in const [
        ('squat', 'squat'),
        ('hip-hinge', 'hip hinge'),
        ('lunge', 'lunge'),
        ('push-up', 'push-up'),
        ('plank', 'plank'),
        ('farmer-carry', 'farmer carry'),
      ])
        {
          'slug': slug,
          'name': name,
          'loop_url': '',
          'poster_url': '',
          'cue': slug == 'farmer-carry'
              ? {
                  'en': 'Stand tall and walk slowly.',
                  'id': 'Berdiri tegak dan jalan pelan.',
                }
              : null,
        },
    ],
  },
  'GET /v1/notifications': {
    'notifications': [
      _notice('n1', 'move_requested', 'friday'),
      _notice('n2', 'balance_report'),
      _notice('n3', 'confirmed', 'friday'),
      _notice('n4', 'solo_done'),
    ],
  },
  'GET /v1/notification-settings': {
    'requests': true,
    'changes': true,
    'reminders': true,
  },
  'GET /v1/people': samplePeople,
  'POST /v1/invites': {'code': '1f2e3d4c5b6a7980'},
  'GET /v1/people/[^/]+/removal-check': {
    'display_name': 'Jon Park',
    'sessions': [
      bookingJson('eva-1', day: 24, client: 'Eva Stone', trainer: 'Jon Park'),
      bookingJson('eva-2', day: 31, client: 'Eva Stone', trainer: 'Jon Park'),
      bookingJson('leo-1', day: 25, client: 'Leo Grant', trainer: 'Jon Park'),
    ],
    'covers': [bookingJson('cover-1', day: 26, trainer: 'Jon Park')],
    'clients': [
      {
        'user_id': 'eva',
        'display_name': 'Eva Stone',
        'sessions': 2,
        'fixed_weeks': 1,
      },
      {
        'user_id': 'leo',
        'display_name': 'Leo Grant',
        'sessions': 1,
        'fixed_weeks': 0,
      },
    ],
  },
  'GET /v1/reports/weekly': {
    'week_start': '2026-12-21',
    'totals': _totals(24, 3, 1, 2),
    'previous': _totals(22, 4, 2, 1),
    'trainers': [
      {'name': 'Alex Rivera', 'totals': _totals(14, 1, 0, 1)},
      {'name': 'Jon Park', 'totals': _totals(10, 2, 1, 1)},
    ],
    'sessions': [
      bookingJson(
        'm1',
        day: 21,
        hour: 8,
        client: 'Jordan Lee',
        status: 'no_show',
      ),
      bookingJson(
        'm2',
        day: 22,
        hour: 18,
        client: 'Kai Moreno',
        status: 'no_show',
      ),
    ],
    'clients_to_contact': [
      {
        'user_id': 'ruby',
        'name': 'Ruby Tan',
        'trainer_name': '',
        'last_session_at': null,
      },
      {
        'user_id': 'kai',
        'name': 'Kai Moreno',
        'trainer_name': 'Alex Rivera',
        'last_session_at': _at(5, 7),
      },
    ],
  },
};

/// What a manager sees on Today.
final sampleBranchHome = {
  'attention': const [
    {
      'code': 'client_without_trainer',
      'params': {'name': 'Ruby Tan'},
    },
    {
      'code': 'invite_not_accepted',
      'params': {'email': 'omar@harbor.club'},
    },
  ],
  'sessions': [bookingJson('now', day: 23)],
};

/// What a center account sees on Today.
final sampleCenterHome = {
  'branches': const [
    {
      'name': 'Downtown',
      'sessions_today': 5,
      'requests_waiting': 1,
      'clients_without_pt': 1,
    },
    {
      'name': 'Riverside',
      'sessions_today': 2,
      'requests_waiting': 0,
      'clients_without_pt': 0,
    },
  ],
  'sessions': [
    {...bookingJson('now', day: 23), 'branch_name': 'Downtown'},
  ],
};

const _branches = [
  {'id': 'downtown', 'name': 'Downtown'},
  {'id': 'riverside', 'name': 'Riverside'},
];

/// The person who holds one role at Harbor Club.
Profile samplePerson(String role) {
  final (id, name) = switch (role) {
    'trainer' => ('alex', 'Alex Rivera'),
    'manager' => ('lee', 'Lee Park'),
    'center_admin' => ('ada', 'Ada Voss'),
    _ => ('maya', 'Maya Chen'),
  };
  return Profile.fromJson({
    'id': id,
    'email': '$id@harbor.club',
    'display_name': name,
    'account_type': role,
    'memberships': [
      {
        'role': role,
        'status': 'active',
        'fitness_center_id': 'harbor',
        'center_name': 'Harbor Club',
        'branch_name': 'Downtown',
        if (role == 'manager' || role == 'center_admin') 'branches': _branches,
      },
      if (role == 'client')
        {
          'role': role,
          'status': 'active',
          'fitness_center_id': 'north',
          'center_name': 'North Gym',
          'branch_name': 'Kemang',
        },
    ],
  });
}

Desk sampleDesk(
  String role, {
  SampleClub? club,
  LocalStore? store,
  AccountActions account = const AccountActions(),
  DateTime? now,
}) {
  final person = samplePerson(role);
  final shelf = store ?? MemoryLocalStore();
  return Desk(
    api: club ?? SampleClub(),
    store: shelf,
    settings: AppSettings(shelf),
    person: person,
    membership: person.memberships.first,
    account: account,
    now: () => now ?? sampleNow,
  );
}

/// One page of the catalogue. The page test opens every one of them on a small
/// phone, in both languages.
typedef SamplePage = (String name, Widget Function() page);

/// A tab shows inside a [Scaffold], as the shell does it.
Widget tabPage(Widget tab) => Scaffold(body: SafeArea(child: tab));
