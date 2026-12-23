import 'dart:convert';

import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/storage/local_store.dart';
import '../auth/auth_api.dart';
import '../exercise/movement.dart';
import '../schedule/domain/log.dart';

/// One exercise of a solo day.
class SoloItem {
  const SoloItem({
    required this.name,
    this.slug = '',
    this.sets = 3,
    this.reps = 8,
    this.rest = 60,
  });

  final String slug;
  final String name;
  final int sets;
  final int reps;
  final int rest;

  Map<String, Object> toJson() => {
    'slug': slug,
    'name': name,
    'sets': sets,
    'reps': reps,
    'rest_seconds': rest,
  };

  factory SoloItem.fromJson(Map<String, dynamic> json) => SoloItem(
    slug: json['slug'] as String? ?? '',
    name: titled(json['name'] as String? ?? ''),
    sets: json['sets'] as int? ?? 0,
    reps: json['reps'] as int? ?? 0,
    rest: json['rest_seconds'] as int? ?? 0,
  );
}

/// What the number of a movement counts. The API stores one number.
enum SoloUnit { reps, seconds, steps }

SoloUnit soloUnit(String slug) => switch (slug) {
  'plank' => SoloUnit.seconds,
  'farmer-carry' => SoloUnit.steps,
  _ => SoloUnit.reps,
};

String soloCount(AppLocalizations l10n, SoloItem item) =>
    switch (soloUnit(item.slug)) {
      SoloUnit.reps => l10n.reps(item.reps),
      SoloUnit.seconds => l10n.seconds(item.reps),
      SoloUnit.steps => l10n.steps(item.reps),
    };

String soloItemText(AppLocalizations l10n, SoloItem item) =>
    l10n.soloItem(item.sets, soloCount(l10n, item), item.rest);

/// What a client trains alone on one date.
class SoloPlan {
  const SoloPlan({
    required this.id,
    required this.date,
    required this.items,
    this.logged = false,
  });

  final String id;
  final String date;
  final List<SoloItem> items;
  final bool logged;

  factory SoloPlan.fromJson(Map<String, dynamic> json) => SoloPlan(
    id: json['id'] as String? ?? '',
    date: json['plan_date'] as String? ?? '',
    logged: json['logged'] as bool? ?? false,
    items: [for (final row in rowsOf(json, 'items')) SoloItem.fromJson(row)],
  );
}

/// The plan of one date, or null when there is none.
Future<SoloPlan?> loadPlan(
  Backend api,
  String date, {
  String clientId = '',
}) async {
  try {
    final query = Uri(
      queryParameters: {
        'date': date,
        if (clientId.isNotEmpty) 'client_user_id': clientId,
      },
    ).query;
    final plan = SoloPlan.fromJson(await api.get('/v1/solo-plans?$query'));
    return plan.items.isEmpty ? null : plan;
  } on AuthException catch (err) {
    if (err.status == 404) return null;
    rethrow;
  }
}

/// What the client did on a solo day.
class SoloLog {
  const SoloLog({this.exercises = const [], this.note = ''});

  final List<LogExercise> exercises;
  final String note;

  /// An exercise counts when every set is done.
  int get done => [
    for (final row in exercises)
      if (row.sets.isNotEmpty && row.sets.every((set) => set.done)) row,
  ].length;

  Map<String, Object> body({required bool finished}) => {
    'note': note,
    'finished': finished,
    'exercises': [
      for (final row in exercises)
        {
          'name': row.name,
          'sets': [
            for (final set in row.sets)
              {'reps': set.reps, 'load': set.load, 'done': set.done},
          ],
        },
    ],
  };

  factory SoloLog.fromJson(Map<String, dynamic> json) => SoloLog(
    note: json['note'] as String? ?? '',
    exercises: [
      for (final row in rowsOf(json, 'exercises'))
        LogExercise(
          name: titled(row['name'] as String? ?? ''),
          sets: [
            for (final set in rowsOf(row, 'sets'))
              LogSet(
                reps: set['reps'] as int? ?? 0,
                load: '${set['load'] ?? ''}',
                done: set['done'] as bool? ?? false,
              ),
          ],
        ),
    ],
  );
}

/// The ticks of one solo day on this phone, until the API has them.
class SoloDraft {
  const SoloDraft(this.store, this.userId, this.planId);

  final LocalStore store;
  final String userId;
  final String planId;

  String get _key => 'draft.solo.$userId.$planId';

  Future<(SoloLog, bool finished)?> read() async {
    final raw = await store.read(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (SoloLog.fromJson(json), json['finished'] as bool? ?? false);
    } on Object {
      return null;
    }
  }

  Future<void> write(SoloLog log, {required bool finished}) =>
      store.write(_key, jsonEncode(log.body(finished: finished)));

  Future<void> remove() => store.delete(_key);

  /// Sends every solo day that waits for a signal. One the API refuses is
  /// over, so it is dropped: the day is closed or the plan is gone.
  static Future<void> sendWaiting(
    Backend api,
    LocalStore store,
    String userId,
  ) async {
    final prefix = 'draft.solo.$userId.';
    for (final row in (await store.all(prefix)).entries) {
      final id = row.key.substring(prefix.length);
      try {
        await api.put(
          '/v1/solo-plans/$id/log',
          jsonDecode(row.value) as Object,
        );
        await store.delete(row.key);
      } on AuthException catch (err) {
        if (err.status == null || err.status! >= 500 || err.status == 401) {
          return;
        }
        await store.delete(row.key);
      } on Object {
        return;
      }
    }
  }
}
