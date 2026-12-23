import '../../../core/network/backend.dart';

/// One measured set. The load is kilograms, written with a dot.
class LogSet {
  const LogSet({required this.reps, required this.load, this.done = true});

  final int reps;
  final String load;

  /// Only a solo day has sets that are not done.
  final bool done;

  LogSet copyWith({int? reps, String? load, bool? done}) => LogSet(
    reps: reps ?? this.reps,
    load: load ?? this.load,
    done: done ?? this.done,
  );

  Map<String, Object> toJson() => {'reps': reps, 'load': load, 'unit': 'kg'};

  factory LogSet.fromJson(Map<String, dynamic> json) => LogSet(
    reps: json['reps'] as int? ?? 0,
    load: '${json['load'] ?? ''}',
    done: json['done'] as bool? ?? true,
  );
}

/// One exercise and its sets. The name is free text.
class LogExercise {
  const LogExercise({required this.name, required this.sets});

  final String name;
  final List<LogSet> sets;

  /// "52.5" when every set has the same load, or the heaviest one.
  String get load {
    var best = '';
    for (final set in sets) {
      if ((double.tryParse(set.load) ?? 0) >= (double.tryParse(best) ?? -1)) {
        best = set.load;
      }
    }
    return best;
  }

  int get reps => sets.isEmpty ? 0 : sets.first.reps;

  Map<String, Object> toJson() => {
    'name': name,
    'sets': [for (final set in sets) set.toJson()],
  };

  factory LogExercise.fromJson(Map<String, dynamic> json) => LogExercise(
    name: json['name'] as String? ?? '',
    sets: [for (final set in rowsOf(json, 'sets')) LogSet.fromJson(set)],
  );
}

/// What a trainer wrote about one session.
class SessionLog {
  const SessionLog({
    this.note = '',
    this.updatedAt = '',
    this.exercises = const [],
  });

  final String note;

  /// The version of the saved log. An edit sends it back unchanged.
  final String updatedAt;
  final List<LogExercise> exercises;

  bool get isEmpty => note.trim().isEmpty && exercises.isEmpty;

  Map<String, Object> toJson() => {
    'note': note,
    'updated_at': updatedAt,
    'exercises': [for (final row in exercises) row.toJson()],
  };

  factory SessionLog.fromJson(Map<String, dynamic> json) => SessionLog(
    note: json['note'] as String? ?? '',
    updatedAt: json['updated_at'] as String? ?? '',
    exercises: [
      for (final row in rowsOf(json, 'exercises')) LogExercise.fromJson(row),
    ],
  );
}

/// Reads "47,5" and "47.5" as the same load. Null when it is not a load
/// from 0 to 999.99.
String? parseLoad(String raw) {
  final text = raw.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(text)) return null;
  return text;
}

/// One tap of 2.5 kg up or down.
String stepLoad(String raw, double step) {
  final now = double.tryParse(parseLoad(raw) ?? '0') ?? 0;
  final next = (now + step).clamp(0, 999.99);
  final text = next.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'\.?0+$'), '');
}
