import 'dart:convert';
import 'dart:io';

import 'package:weekset/core/config/app_config.dart';
import 'package:weekset/core/firebase/firebase_settings.dart';

const password = 'weekset-device-test';

/// Talks to the API the way other people's phones would, so a test needs no
/// prepared data. Every run makes its own club, and never at a real address.
class Club {
  Club._(this.run);

  final String run;
  final _http = HttpClient();
  final _tokens = <String, String>{};
  final ids = <String, String>{};

  /// The club's clock runs so that it is about noon there now. An hour that
  /// starts in a minute then never crosses midnight.
  late final int _offset = 12 - DateTime.now().toUtc().hour;

  String get timezone => _offset == 0
      ? 'Etc/GMT'
      : 'Etc/GMT${_offset > 0 ? '-' : '+'}${_offset.abs()}';

  String email(String who) => '${who.toLowerCase()}$run@weekset.test';

  static Club open() {
    final host = Uri.parse(AppConfig.apiUrl).host;
    if (!const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(host)) {
      throw StateError('This test makes accounts. Run it on a local API only.');
    }
    if (FirebaseSettings.emulator.isEmpty) {
      throw StateError('Run it with FIREBASE_AUTH_EMULATOR. See README.md.');
    }
    return Club._('${DateTime.now().millisecondsSinceEpoch}');
  }

  Future<Map<String, dynamic>> call(
    String method,
    String path, {
    Object? body,
    String? who,
    String? branch,
  }) async {
    final request = await _http.openUrl(
      method,
      Uri.parse('${AppConfig.apiUrl}$path'),
    );
    request.headers.contentType = ContentType.json;
    if (who != null) {
      request.headers.set('authorization', 'Bearer ${_tokens[who]}');
    }
    if (branch != null) request.headers.set('X-Weekset-Branch', branch);
    if (body != null) request.write(jsonEncode(body));
    final response = await request.close();
    final text = await utf8.decodeStream(response);
    if (response.statusCode >= 300) {
      throw StateError('$method $path: ${response.statusCode} $text');
    }
    final json = text.isEmpty ? null : jsonDecode(text);
    return json is Map<String, dynamic> ? json : {'rows': json};
  }

  /// The person gets a Firebase account first, as the app does it.
  Future<void> _create(
    String who,
    String path,
    Map<String, Object> body,
  ) async {
    final request = await _http.postUrl(
      Uri.parse(
        'http://${FirebaseSettings.emulator}/identitytoolkit.googleapis.com'
        '/v1/accounts:signUp?key=demo',
      ),
    );
    request.headers.contentType = ContentType.json;
    request.write(
      jsonEncode({
        'email': email(who),
        'password': password,
        'returnSecureToken': true,
      }),
    );
    final response = await request.close();
    final text = await utf8.decodeStream(response);
    if (response.statusCode != 200) throw StateError('Firebase: $text');
    _tokens[who] = (jsonDecode(text) as Map)['idToken'] as String;
    final account = await call('POST', path, who: who, body: body);
    ids[who] = account['id'] as String;
  }

  Future<void> openCenter() => _create('Ada', '/v1/fitness-centers', {
    'display_name': 'Ada',
    'center_name': 'Harbor Club',
    'branch_name': 'Downtown',
    'timezone': timezone,
  });

  Future<void> register(String who, String type) => _create(
    who,
    '/v1/auth/signup',
    {'display_name': who, 'account_type': type},
  );

  Future<String> branchId(String name) async {
    final json = await call('GET', '/v1/branches', who: 'Ada');
    for (final row in json['rows'] as List<dynamic>) {
      if ((row as Map<String, dynamic>)['name'] == name) {
        return row['id'] as String;
      }
    }
    throw StateError('No branch $name in $json');
  }

  Future<void> accept(String who, String code) =>
      call('POST', '/v1/invites/accept', body: {'code': code}, who: who);

  Future<void> join(String who, String role, String branch) async {
    await register(who, role);
    final invite = await call(
      'POST',
      '/v1/invites',
      who: 'Ada',
      body: {'email': email(who), 'role': role, 'branch_id': branch},
    );
    await accept(who, invite['code'] as String);
  }

  Future<void> assign(String client, String trainer) => call(
    'POST',
    '/v1/assignments',
    who: 'Ada',
    body: {'client_user_id': ids[client], 'trainer_user_id': ids[trainer]},
  );

  /// The same hours on every day of the week.
  Future<void> openHours(String trainer, List<DateTime> starts) => call(
    'PUT',
    '/v1/availability/template',
    who: trainer,
    body: {
      'windows': [
        for (var day = 0; day < 7; day++)
          for (final start in starts)
            {
              'weekday': day,
              'local_start': _local(start),
              'local_end': _local(start.add(const Duration(hours: 1))),
            },
      ],
    },
  );

  String _local(DateTime at) {
    final there = at.toUtc().add(Duration(hours: _offset));
    String two(int part) => part.toString().padLeft(2, '0');
    return '${two(there.hour)}:${two(there.minute)}';
  }

  /// A booked session that both sides agreed on.
  Future<String> book(String client, String trainer, DateTime start) async {
    final booking = await call(
      'POST',
      '/v1/bookings',
      who: client,
      body: {
        'starts_at': start.toUtc().toIso8601String(),
        'ends_at': start
            .add(const Duration(hours: 1))
            .toUtc()
            .toIso8601String(),
      },
    );
    final id = booking['id'] as String;
    await call('POST', '/v1/bookings/$id/confirm', who: trainer);
    return id;
  }
}

/// The next full minute that is at least [ahead] away.
DateTime minuteIn(Duration ahead) {
  final at = DateTime.now().add(ahead + const Duration(minutes: 1));
  return DateTime(at.year, at.month, at.day, at.hour, at.minute);
}
