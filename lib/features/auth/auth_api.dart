import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../client/domain/trainer_invite.dart';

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

  /// The same membership, looking at one of its branches.
  Membership atBranch(String id) {
    for (final branch in branches) {
      if (branch.id == id) {
        return Membership(
          role: role,
          status: status,
          fitnessCenterId: fitnessCenterId,
          centerName: centerName,
          branchName: branch.name,
          branches: branches,
        );
      }
    }
    return this;
  }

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
  const AuthException(this.message, {this.status, this.code = ''});
  final String message;

  /// The API's stable code. The app chooses its words from it.
  final String code;

  /// The HTTP status, when the API answered.
  final int? status;

  /// Screens show this text.
  @override
  String toString() => message;
}

/// Talks to /v1/auth and /v1/me.
class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? AppConfig.apiUrl;

  /// A weak signal is treated as no signal after this long.
  static const _patience = Duration(seconds: 20);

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

  /// A trainer without a center. They own a small workspace and train there.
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

  /// Who the invite connects to. It does not join yet.
  Future<TrainerInvite> previewTrainerInvite(String token) async {
    final response = await _client
        .get(
          Uri.parse(
            '$baseUrl/v1/client-invites/preview'
            '?token=${Uri.encodeQueryComponent(token)}',
          ),
        )
        .timeout(_patience);
    if (response.statusCode != 200) {
      throw _failure(response, 'invite is not valid');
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
    throw _failure(response, 'invite is not valid');
  }

  Future<void> acceptInvite(String code) async {
    final response = await _send('POST', '/v1/invites/accept', {'code': code});
    if (response.statusCode == 204) return;
    throw _failure(response, 'invite is not valid');
  }

  /// One signed-in call. An empty answer is an empty map. Throws an
  /// [AuthException] with the API's code when it is refused.
  Future<Map<String, dynamic>> call(
    String method,
    String path, {
    required String accessToken,
    String? centerId,
    String? branchId,
    Object? body,
  }) async {
    final response = await _authed(
      method,
      path,
      accessToken,
      centerId: centerId,
      branchId: branchId,
      body: body,
    );
    if (response.statusCode >= 300) {
      throw _failure(response, 'unexpected error');
    }
    if (response.body.isEmpty) return const {};
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    final response = await _send('POST', '/v1/auth/password/reset', {
      'token': token,
      'password': password,
    });
    if (response.statusCode != 204) {
      throw _failure(response, 'unexpected error');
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
        code: 'unauthorized',
      );
    }
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw _failure(response, 'unexpected error');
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
    return _client
        .post(
          Uri.parse('$baseUrl$path'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(_patience);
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
      final sent = switch (method) {
        'GET' => _client.get(uri, headers: headers),
        'DELETE' => _client.delete(uri, headers: headers),
        'PATCH' => _client.patch(uri, headers: headers, body: jsonEncode(body)),
        'PUT' => _client.put(uri, headers: headers, body: jsonEncode(body)),
        _ => _client.post(uri, headers: headers, body: jsonEncode(body)),
      };
      return sent.timeout(_patience);
    }

    final response = await send(accessToken);
    if (response.statusCode != 401) return response;
    final renewed = await onExpired?.call(accessToken);
    if (renewed == null) return response;
    return send(renewed);
  }

  AuthException _failure(http.Response response, String fallback) {
    var message = fallback;
    var code = '';
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>?;
      code = error?['code'] as String? ?? '';
      final said = error?['message'] as String? ?? '';
      if (said.isNotEmpty) message = said;
    } on Object {
      // The fallback is safe to show.
    }
    return AuthException(message, status: response.statusCode, code: code);
  }
}
