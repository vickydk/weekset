import 'dart:convert';

import 'package:http/http.dart' as http;

import '../balance/domain/session_balance.dart';
import '../client/domain/trainer_invite.dart';
import '../home/home_card.dart';
import '../schedule/availability_week.dart';
import '../schedule/cancel_session_dialog.dart';
import '../schedule/client_week.dart';
import '../schedule/history_page.dart';
import '../schedule/inbox.dart';
import '../schedule/session_log.dart';
import '../schedule/session_policy.dart';
import '../exercise/exercise_library.dart';
import '../trainer/domain/clients_page.dart';

/// The signed-in person. Memberships decide whether a menu opens.
class Profile {
  const Profile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.accountType,
    required this.memberships,
  });

  final String id;
  final String email;
  final String displayName;
  final String accountType;
  final List<Membership> memberships;

  bool get hasActiveMembership =>
      memberships.any((row) => row.status == 'active');

  bool get onlySuspended =>
      memberships.isNotEmpty &&
      memberships.every((row) => row.status == 'suspended');

  Membership? get activeMembership {
    for (final row in memberships) {
      if (row.status == 'active') return row;
    }
    return null;
  }

  factory Profile.fromJson(Map<String, dynamic> json) {
    final raw = json['memberships'] as List<dynamic>? ?? const [];
    return Profile(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      accountType: json['account_type'] as String? ?? '',
      memberships: raw
          .map((row) => Membership.fromJson(row as Map<String, dynamic>))
          .toList(),
    );
  }
}

class BranchName {
  const BranchName({required this.id, required this.name});

  final String id;
  final String name;
}

class Membership {
  const Membership({
    required this.role,
    required this.status,
    required this.fitnessCenterId,
    required this.centerName,
    this.branchName,
    this.branches = const [],
  });

  final String role;
  final String status;
  final String fitnessCenterId;
  final String centerName;
  final String? branchName;
  final List<BranchName> branches;

  factory Membership.fromJson(Map<String, dynamic> json) {
    final raw = json['branches'] as List<dynamic>? ?? const [];
    return Membership(
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      fitnessCenterId: json['fitness_center_id'] as String? ?? '',
      centerName: json['center_name'] as String? ?? '',
      branchName: json['branch_name'] as String?,
      branches: raw
          .map(
            (row) => BranchName(
              id: (row as Map<String, dynamic>)['id'] as String? ?? '',
              name: row['name'] as String? ?? '',
            ),
          )
          .toList(),
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.profile,
  });

  final String accessToken;
  final String refreshToken;
  final Profile profile;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String? ?? '',
      refreshToken: json['refresh_token'] as String? ?? '',
      profile: Profile.fromJson(json),
    );
  }
}

class AuthException implements Exception {
  const AuthException(this.message, {this.status});
  final String message;

  /// The HTTP status, when the API answered.
  final int? status;

  /// Screens show this text.
  @override
  String toString() => message;
}

class PersonRow {
  const PersonRow({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.role,
    required this.status,
    required this.branchId,
    required this.branchName,
    required this.trainerName,
  });

  final String userId;
  final String displayName;
  final String email;
  final String role;
  final String status;
  final String branchId;
  final String branchName;
  final String trainerName;

  factory PersonRow.fromJson(Map<String, dynamic> json) {
    return PersonRow(
      userId: json['user_id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      status: json['status'] as String? ?? '',
      branchId: json['branch_id'] as String? ?? '',
      branchName: json['branch_name'] as String? ?? '',
      trainerName: json['trainer_name'] as String? ?? '',
    );
  }
}

class OpenInvite {
  const OpenInvite({
    required this.email,
    required this.role,
    required this.branchName,
  });

  final String email;
  final String role;
  final String branchName;

  factory OpenInvite.fromJson(Map<String, dynamic> json) {
    return OpenInvite(
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
      branchName: json['branch_name'] as String? ?? '',
    );
  }
}

class PeoplePage {
  const PeoplePage({required this.people, required this.invites});

  final List<PersonRow> people;
  final List<OpenInvite> invites;

  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final people = json['people'] as List<dynamic>? ?? const [];
    final invites = json['invites'] as List<dynamic>? ?? const [];
    return PeoplePage(
      people: people
          .map((row) => PersonRow.fromJson(row as Map<String, dynamic>))
          .toList(),
      invites: invites
          .map((row) => OpenInvite.fromJson(row as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Talks to /v1/auth and /v1/me.
class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'API_URL',
            defaultValue: 'http://localhost:8080',
          );

  final http.Client _client;
  final String baseUrl;

  /// Called when a signed-in request gets 401. Returns a new access token, or
  /// null when the person has to log in again.
  Future<String?> Function(String expired)? onExpired;

  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
    required String accountType,
  }) {
    return _session('POST', '/v1/auth/register', {
      'email': email,
      'password': password,
      'display_name': displayName,
      'account_type': accountType,
    });
  }

  Future<AuthSession> openCenter({
    required String email,
    required String password,
    required String displayName,
    required String centerName,
    required String branchName,
    required String timezone,
  }) {
    return _session('POST', '/v1/fitness-centers', {
      'email': email,
      'password': password,
      'display_name': displayName,
      'center_name': centerName,
      'branch_name': branchName,
      'timezone': timezone,
    });
  }

  /// A PT without a center. They own a small workspace and train there.
  Future<AuthSession> openWorkspace({
    required String email,
    required String password,
    required String displayName,
    required String workplaceName,
    required String timezone,
  }) {
    return _session('POST', '/v1/trainer-workspaces', {
      'email': email,
      'password': password,
      'display_name': displayName,
      'workplace_name': workplaceName,
      'timezone': timezone,
    });
  }

  /// The PT's clients. The invites are null when a center manages the clients.
  Future<ClientsPage> clientsPage({
    required String accessToken,
    String? centerId,
  }) async {
    final clients = await _authed(
      'GET',
      '/v1/clients',
      accessToken,
      centerId: centerId,
    );
    if (clients.statusCode != 200) {
      throw AuthException(_errorMessage(clients, 'unexpected error'));
    }
    final invites = await _authed(
      'GET',
      '/v1/client-invites',
      accessToken,
      centerId: centerId,
    );
    if (invites.statusCode != 200 && invites.statusCode != 404) {
      throw AuthException(_errorMessage(invites, 'unexpected error'));
    }
    final rows = jsonDecode(clients.body) as Map<String, dynamic>;
    final open = jsonDecode(invites.body) as Map<String, dynamic>;
    return ClientsPage(
      clients: [
        for (final raw in rows['clients'] as List<dynamic>? ?? [])
          ClientRow.fromJson(raw as Map<String, dynamic>),
      ],
      invites: invites.statusCode == 404
          ? null
          : [
              for (final raw in open['invites'] as List<dynamic>? ?? [])
                OpenClientInvite.fromJson(raw as Map<String, dynamic>),
            ],
    );
  }

  Future<NewClientInvite> inviteClient({
    required String accessToken,
    required String clientName,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/client-invites',
      accessToken,
      centerId: centerId,
      body: {'client_name': clientName},
    );
    if (response.statusCode != 201) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
    return NewClientInvite.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> revokeClientInvite({
    required String accessToken,
    required String id,
    String? centerId,
  }) async {
    final response = await _authed(
      'DELETE',
      '/v1/client-invites/$id',
      accessToken,
      centerId: centerId,
    );
    // Not found means it was used or cancelled already. The list reloads.
    if (response.statusCode != 204 && response.statusCode != 404) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
  }

  /// Who the invite connects to. It does not join yet.
  Future<TrainerInvite> previewTrainerInvite(String token) async {
    final response = await _client.get(
      Uri.parse('$baseUrl/v1/client-invites/preview?token=$token'),
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'invite is not valid'),
        status: response.statusCode,
      );
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return TrainerInvite(
      token: token,
      trainerName: json['trainer_name'] as String? ?? '',
      workplaceName: json['workplace_name'] as String? ?? '',
    );
  }

  Future<void> acceptTrainerInvite({
    required String accessToken,
    required String token,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/client-invites/accept',
      accessToken,
      body: {'token': token},
    );
    if (response.statusCode == 204) return;
    throw AuthException(
      _errorMessage(response, 'invite is not valid'),
      status: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> addBranch({
    required String accessToken,
    required String name,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/branches',
      accessToken,
      body: {'name': name},
    );
    if (response.statusCode != 201) {
      throw const AuthException('unexpected error');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<String> inviteManager({
    required String accessToken,
    required String email,
    required List<String> branchIds,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/invites',
      accessToken,
      body: {'email': email, 'role': 'manager', 'branch_ids': branchIds},
    );
    if (response.statusCode != 201) {
      throw const AuthException('That person cannot be invited.');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['code'] as String? ?? '';
  }

  Future<void> acceptInvite(String code) async {
    final response = await _send('POST', '/v1/invites/accept', {'code': code});
    if (response.statusCode == 204) return;
    throw AuthException(_errorMessage(response, 'invite is not valid'));
  }

  Future<HomeCard> home({
    required String accessToken,
    String? centerId,
    String? branchId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/home',
      accessToken,
      branchId: branchId,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
    return HomeCard.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<AvailabilityPage> availability({
    required String accessToken,
    required String from,
    required String to,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/availability?from=$from&to=$to',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
    return AvailabilityPage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> replaceTemplate({
    required String accessToken,
    required List<TemplateWindow> windows,
    String? centerId,
  }) async {
    final response = await _authed(
      'PUT',
      '/v1/availability/template',
      accessToken,
      centerId: centerId,
      body: {
        'windows': [
          for (final window in windows)
            {
              'weekday': window.weekday,
              'local_start': window.localStart,
              'local_end': window.localEnd,
            },
        ],
      },
    );
    if (response.statusCode != 204) {
      throw AuthException(_errorMessage(response, 'check the hours'));
    }
  }

  Future<void> closeHour({
    required String accessToken,
    required String startsAt,
    required String endsAt,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/availability/exceptions',
      accessToken,
      centerId: centerId,
      body: {'starts_at': startsAt, 'ends_at': endsAt},
    );
    if (response.statusCode != 201) {
      throw AuthException(_errorMessage(response, 'check the hours'));
    }
  }

  Future<void> reopenHour({
    required String accessToken,
    required String id,
    String? centerId,
  }) async {
    final response = await _authed(
      'DELETE',
      '/v1/availability/exceptions/$id',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 204) {
      throw AuthException(_errorMessage(response, 'check the hours'));
    }
  }

  Future<List<WeekBooking>> bookings({
    required String accessToken,
    required String from,
    required String to,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/bookings?from=$from&to=$to',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return [
      for (final raw in json['bookings'] as List<dynamic>? ?? [])
        WeekBooking.fromJson(raw as Map<String, dynamic>),
    ];
  }

  Future<void> requestBooking({
    required String accessToken,
    required String startsAt,
    required String endsAt,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/bookings',
      accessToken,
      centerId: centerId,
      body: {'starts_at': startsAt, 'ends_at': endsAt},
    );
    if (response.statusCode != 201) {
      throw AuthException(_errorMessage(response, 'hour is already booked'));
    }
  }

  Future<void> repeatBooking({
    required String accessToken,
    required String startsAt,
    required String endsAt,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/booking-series',
      accessToken,
      centerId: centerId,
      body: {'starts_at': startsAt, 'ends_at': endsAt},
    );
    if (response.statusCode != 201) {
      throw AuthException(_errorMessage(response, 'hour is already booked'));
    }
  }

  Future<void> skipOccurrence({
    required String accessToken,
    required String seriesId,
    required String occurrenceOn,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/booking-series/$seriesId/skip',
      accessToken,
      centerId: centerId,
      body: {'occurrence_on': occurrenceOn},
    );
    if (response.statusCode != 204) {
      throw AuthException(
        _errorMessage(response, 'check the hours'),
        status: response.statusCode,
      );
    }
  }

  Future<void> decideBooking({
    required String accessToken,
    required String id,
    required String action,
    String? centerId,
    String? branchId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/bookings/$id/$action',
      accessToken,
      centerId: centerId,
      branchId: branchId,
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'check the hours'),
        status: response.statusCode,
      );
    }
  }

  /// The PT's own rule, or the rule of the client's PT.
  Future<SessionPolicy> sessionPolicy({
    required String accessToken,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/session-policy',
      accessToken,
      centerId: centerId,
    );
    _expect(response, 200);
    return SessionPolicy.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> saveSessionPolicy({
    required String accessToken,
    required SessionPolicy policy,
    String? centerId,
  }) async {
    final response = await _authed(
      'PUT',
      '/v1/session-policy',
      accessToken,
      centerId: centerId,
      body: policy.toJson(),
    );
    _expect(response, 200);
  }

  /// The client's own balance, or the balance of one of the PT's clients.
  Future<SessionBalance> balance({
    required String accessToken,
    String? clientId,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      clientId == null ? '/v1/balance' : '/v1/clients/$clientId/balance',
      accessToken,
      centerId: centerId,
    );
    _expect(response, 200);
    return SessionBalance.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> addBalanceEntry({
    required String accessToken,
    required String clientId,
    required String reason,
    required int delta,
    required String note,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/clients/$clientId/balance/entries',
      accessToken,
      centerId: centerId,
      body: {'reason': reason, 'delta': delta, 'note': note},
    );
    _expect(response, 201);
  }

  Future<void> setValidUntil({
    required String accessToken,
    required String clientId,
    required String date,
    String? centerId,
  }) async {
    final response = await _authed(
      'PUT',
      '/v1/clients/$clientId/balance/valid-until',
      accessToken,
      centerId: centerId,
      body: {'valid_until': date},
    );
    _expect(response, 204);
  }

  Future<void> reportBalanceEntry({
    required String accessToken,
    required String id,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/balance/entries/$id/report',
      accessToken,
      centerId: centerId,
    );
    _expect(response, 204);
  }

  void _expect(http.Response response, int status) {
    if (response.statusCode == status) return;
    throw AuthException(
      _errorMessage(response, 'unexpected error'),
      status: response.statusCode,
    );
  }

  /// Whether a cancel is late and counts, if it happened now.
  Future<CancelPreview> previewCancel({
    required String accessToken,
    required String id,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/bookings/$id/cancel-preview',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'unexpected error'),
        status: response.statusCode,
      );
    }
    return CancelPreview.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// Confirms or declines every waiting date of a fixed week.
  Future<void> decideSeries({
    required String accessToken,
    required String seriesId,
    required String action,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/booking-series/$seriesId/$action',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'check the hours'),
        status: response.statusCode,
      );
    }
  }

  /// Finished sessions, newest first. Pass [HistoryPage.nextBefore] as
  /// [before] for the next page.
  Future<HistoryPage> history({
    required String accessToken,
    String before = '',
    String? centerId,
  }) async {
    final query = before.isEmpty
        ? ''
        : '?before=${Uri.encodeQueryComponent(before)}';
    final response = await _authed(
      'GET',
      '/v1/history$query',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'unexpected error'),
        status: response.statusCode,
      );
    }
    return HistoryPage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<WeekBooking>> timetable({
    required String accessToken,
    required String from,
    required String to,
    String? centerId,
    String? branchId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/timetable?from=$from&to=$to',
      accessToken,
      centerId: centerId,
      branchId: branchId,
    );
    if (response.statusCode != 200) {
      throw AuthException(_errorMessage(response, 'unexpected error'));
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return [
      for (final raw in json['sessions'] as List<dynamic>? ?? [])
        WeekBooking.fromJson(raw as Map<String, dynamic>),
    ];
  }

  Future<List<Notice>> notifications({
    required String accessToken,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/notifications',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw const AuthException('unexpected error');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return [
      for (final raw in json['notifications'] as List<dynamic>? ?? [])
        Notice.fromJson(raw as Map<String, dynamic>),
    ];
  }

  Future<Notice> openNotification({
    required String accessToken,
    required String id,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/notifications/$id/read',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw const AuthException('unexpected error');
    }
    return Notice.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<Movement>> exercises({required String accessToken}) async {
    final response = await _authed('GET', '/v1/exercises', accessToken);
    if (response.statusCode != 200) {
      throw const AuthException('unexpected error');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return [
      for (final raw in json['exercises'] as List<dynamic>? ?? [])
        Movement.fromJson(raw as Map<String, dynamic>),
    ];
  }

  Future<List<AssignedClient>> trainerClients({
    required String accessToken,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/solo-plans/clients',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) return const [];
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return [
      for (final raw in json['clients'] as List<dynamic>? ?? [])
        AssignedClient(
          id: (raw as Map<String, dynamic>)['user_id'] as String? ?? '',
          name: raw['display_name'] as String? ?? '',
        ),
    ];
  }

  Future<void> assignSolo({
    required String accessToken,
    required String clientId,
    required String planDate,
    required String slug,
    String? centerId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/solo-plans',
      accessToken,
      centerId: centerId,
      body: {
        'client_user_id': clientId,
        'plan_date': planDate,
        'items': [
          {'slug': slug, 'sets': 3, 'reps': 8, 'rest_seconds': 60},
        ],
      },
    );
    if (response.statusCode != 201) {
      throw AuthException(_errorMessage(response, 'check the plan'));
    }
  }

  /// [seen] is the `updated_at` of the log being edited. A first log leaves it
  /// out. The API refuses a save that would replace a newer log.
  Future<void> writeLog({
    required String accessToken,
    required String bookingId,
    required String note,
    required List<LogExercise> exercises,
    String? seen,
    String? centerId,
  }) async {
    final response = await _authed(
      'PUT',
      '/v1/bookings/$bookingId/log',
      accessToken,
      centerId: centerId,
      body: {
        'note': note,
        'exercises': [for (final exercise in exercises) exercise.toJson()],
        'expected_updated_at': ?seen,
      },
    );
    if (response.statusCode != 200) {
      throw AuthException(
        _errorMessage(response, 'check the session'),
        status: response.statusCode,
      );
    }
  }

  Future<SessionLogView> readLog({
    required String accessToken,
    required String bookingId,
    String? centerId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/bookings/$bookingId/log',
      accessToken,
      centerId: centerId,
    );
    if (response.statusCode != 200) {
      throw AuthException(_errorMessage(response, 'not found'));
    }
    return SessionLogView.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<PeoplePage> people({
    required String accessToken,
    String? branchId,
  }) async {
    final response = await _authed(
      'GET',
      '/v1/people',
      accessToken,
      branchId: branchId,
    );
    if (response.statusCode != 200) {
      throw const AuthException('unexpected error');
    }
    return PeoplePage.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<String> invitePerson({
    required String accessToken,
    required String email,
    required String role,
    required String branchId,
    String? headerBranchId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/invites',
      accessToken,
      branchId: headerBranchId,
      body: {'email': email, 'role': role, 'branch_id': branchId},
    );
    if (response.statusCode != 201) {
      throw AuthException(
        _errorMessage(response, 'That person cannot be invited.'),
      );
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['code'] as String? ?? '';
  }

  Future<void> assignTrainer({
    required String accessToken,
    required String clientUserId,
    required String trainerUserId,
    String? branchId,
  }) async {
    final response = await _authed(
      'POST',
      '/v1/assignments',
      accessToken,
      branchId: branchId,
      body: {'client_user_id': clientUserId, 'trainer_user_id': trainerUserId},
    );
    if (response.statusCode != 204) {
      throw AuthException(
        _errorMessage(response, 'That PT is not at this branch.'),
      );
    }
  }

  Future<void> suspendPerson({
    required String accessToken,
    required String userId,
    String? branchId,
  }) {
    return _personAction(accessToken, userId, 'suspend', branchId);
  }

  Future<void> restorePerson({
    required String accessToken,
    required String userId,
    String? branchId,
  }) {
    return _personAction(accessToken, userId, 'restore', branchId);
  }

  Future<void> removePerson({
    required String accessToken,
    required String userId,
    String? branchId,
  }) async {
    final response = await _authed(
      'DELETE',
      '/v1/people/$userId',
      accessToken,
      branchId: branchId,
    );
    if (response.statusCode != 204) {
      throw const AuthException('That person cannot be removed.');
    }
  }

  Future<void> replaceManagerBranches({
    required String accessToken,
    required String userId,
    required List<String> branchIds,
  }) async {
    final response = await _authed(
      'PATCH',
      '/v1/people/$userId',
      accessToken,
      body: {'branch_ids': branchIds},
    );
    if (response.statusCode != 204) {
      throw const AuthException('Those branches cannot be saved.');
    }
  }

  Future<void> _personAction(
    String accessToken,
    String userId,
    String action,
    String? branchId,
  ) async {
    final response = await _authed(
      'POST',
      '/v1/people/$userId/$action',
      accessToken,
      branchId: branchId,
    );
    if (response.statusCode != 204) {
      throw const AuthException('That change was not allowed.');
    }
  }

  Future<AuthSession> login({required String email, required String password}) {
    return _session('POST', '/v1/auth/login', {
      'email': email,
      'password': password,
    });
  }

  Future<AuthSession> refresh(String refreshToken) {
    return _session('POST', '/v1/auth/refresh', {
      'refresh_token': refreshToken,
    });
  }

  Future<void> logout(String refreshToken) async {
    await _send('POST', '/v1/auth/logout', {'refresh_token': refreshToken});
  }

  Future<void> forgot(String email) async {
    await _send('POST', '/v1/auth/password/forgot', {'email': email});
  }

  Future<Profile> me(String accessToken) async {
    final response = await _authed('GET', '/v1/me', accessToken);
    if (response.statusCode == 401) {
      throw const AuthException('unauthorized', status: 401);
    }
    if (response.statusCode != 200) {
      throw const AuthException('unexpected error');
    }
    return Profile.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<AuthSession> _session(
    String method,
    String path,
    Map<String, Object> body,
  ) async {
    final response = await _send(method, path, body);
    if (response.statusCode == 401) {
      throw const AuthException(
        'That email or password is not right.',
        status: 401,
      );
    }
    if (response.statusCode == 409) {
      throw const AuthException('email already in use');
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw const AuthException('unexpected error');
    }
    return AuthSession.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<http.Response> _send(
    String method,
    String path,
    Map<String, Object> body,
  ) {
    return _client.post(
      Uri.parse('$baseUrl$path'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
  }

  /// Sends a signed-in request. An expired token is renewed once, and the
  /// request is sent again. The API refused the first one before doing any work.
  Future<http.Response> _authed(
    String method,
    String path,
    String accessToken, {
    String? branchId,
    String? centerId,
    Object? body,
  }) async {
    Future<http.Response> send(String token) {
      final headers = {
        'Authorization': 'Bearer $token',
        if (body != null) 'Content-Type': 'application/json',
        if (centerId != null && centerId.isNotEmpty)
          'X-Weekset-Center': centerId,
        if (branchId != null && branchId.isNotEmpty)
          'X-Weekset-Branch': branchId,
      };
      final uri = Uri.parse('$baseUrl$path');
      return switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'DELETE' => _client.delete(uri, headers: headers),
        'PATCH' => _client.patch(uri, headers: headers, body: jsonEncode(body)),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        _ => _client.post(uri, headers: headers, body: jsonEncode(body)),
      };
    }

    final response = await send(accessToken);
    if (response.statusCode != 401) return response;
    final renewed = await onExpired?.call(accessToken);
    if (renewed == null) return response;
    return send(renewed);
  }

  String _errorMessage(http.Response response, String fallback) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>?;
      final message = error?['message'] as String?;
      if (message != null && message.isNotEmpty) return message;
    } on Object {
      // The fallback is safe to show.
    }
    return fallback;
  }
}
