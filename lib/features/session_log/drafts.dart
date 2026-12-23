import 'dart:convert';

import '../../core/network/backend.dart';
import '../../core/storage/local_store.dart';
import '../auth/auth_api.dart';
import '../schedule/domain/log.dart';

const draftPrefix = 'draft.';

/// A log that is only on this phone. It is written after every change, so a
/// lost signal or a closed app loses nothing.
class LogDraft {
  const LogDraft({
    required this.log,
    required this.savedAt,
    this.waiting = false,
  });

  final SessionLog log;
  final DateTime savedAt;

  /// The trainer pressed Finish, but the API has not taken it yet.
  final bool waiting;

  String encode() => jsonEncode({
    'log': log.toJson(),
    'saved_at': savedAt.toIso8601String(),
    'waiting': waiting,
  });

  static LogDraft? decode(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return LogDraft(
        log: SessionLog.fromJson(json['log'] as Map<String, dynamic>),
        savedAt: DateTime.parse(json['saved_at'] as String),
        waiting: json['waiting'] as bool? ?? false,
      );
    } on Object {
      // A draft this version cannot read is worth nothing.
      return null;
    }
  }
}

/// The drafts of one person on this phone.
class LogDrafts {
  const LogDrafts(this.store, this.userId);

  final LocalStore store;
  final String userId;

  String get _prefix => '${draftPrefix}log.$userId.';

  Future<LogDraft?> read(String bookingId) async =>
      LogDraft.decode(await store.read('$_prefix$bookingId'));

  Future<void> write(String bookingId, LogDraft draft) =>
      store.write('$_prefix$bookingId', draft.encode());

  Future<void> remove(String bookingId) => store.delete('$_prefix$bookingId');

  /// Sends every log that waits for a signal, and returns how many arrived. One
  /// that changed on another phone stays, and the trainer chooses.
  Future<int> sendWaiting(Backend api) async {
    final rows = await store.all(_prefix);
    var sent = 0;
    for (final row in rows.entries) {
      final draft = LogDraft.decode(row.value);
      if (draft == null || !draft.waiting) continue;
      final id = row.key.substring(_prefix.length);
      try {
        await sendLog(api, id, draft.log);
        await remove(id);
        sent++;
      } on AuthException catch (err) {
        // A refused log stays for the trainer. No signal, a server in trouble
        // or an ended session ends this round.
        final status = err.status ?? 500;
        if (status >= 500 || status == 401) return sent;
      } on Object {
        return sent;
      }
    }
    return sent;
  }
}

/// Saves a log. The version is sent only for a log that exists.
Future<SessionLog> sendLog(
  Backend api,
  String bookingId,
  SessionLog log,
) async => SessionLog.fromJson(
  await api.put('/v1/bookings/$bookingId/log', {
    'note': log.note,
    'exercises': [for (final row in log.exercises) row.toJson()],
    if (log.updatedAt.isNotEmpty) 'expected_updated_at': log.updatedAt,
  }),
);

/// Whether signing out would lose something that never reached the API.
Future<bool> hasUnsentDrafts(LocalStore store) async =>
    (await store.all(draftPrefix)).isNotEmpty;

Future<void> dropDrafts(LocalStore store) async {
  for (final key in (await store.all(draftPrefix)).keys) {
    await store.delete(key);
  }
}
