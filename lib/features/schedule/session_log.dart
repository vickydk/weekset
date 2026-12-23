/// One measured set. The load is kilograms, written with a dot.
class LogSet {
  const LogSet({required this.reps, required this.load});

  final int reps;
  final String load;

  Map<String, Object> toJson() => {'reps': reps, 'load': load, 'unit': 'kg'};
}

/// One exercise and its sets. The name is free text.
class LogExercise {
  const LogExercise({required this.name, required this.sets});

  final String name;
  final List<LogSet> sets;

  Map<String, Object> toJson() => {
    'name': name,
    'sets': [for (final set in sets) set.toJson()],
  };
}

/// A finished session the client can read and cannot edit.
class SessionLogView {
  const SessionLogView({
    required this.note,
    required this.updatedAt,
    required this.exercises,
  });

  final String note;

  /// The version of this log. An edit sends it back unchanged.
  final String updatedAt;
  final List<LogExercise> exercises;

  List<String> get lines => [
    for (final exercise in exercises)
      for (final set in exercise.sets)
        '${exercise.name}  ${set.reps} × ${set.load} kg',
  ];

  factory SessionLogView.fromJson(Map<String, dynamic> json) {
    return SessionLogView(
      note: json['note'] as String? ?? '',
      updatedAt: json['updated_at'] as String? ?? '',
      exercises: [
        for (final raw in json['exercises'] as List<dynamic>? ?? [])
          _exercise(raw as Map<String, dynamic>),
      ],
    );
  }

  static LogExercise _exercise(Map<String, dynamic> json) {
    return LogExercise(
      name: json['name'] as String? ?? '',
      sets: [
        for (final raw in json['sets'] as List<dynamic>? ?? [])
          LogSet(
            reps: (raw as Map<String, dynamic>)['reps'] as int? ?? 0,
            load: '${raw['load'] ?? ''}',
          ),
      ],
    );
  }
}

/// Reads "47,5" and "47.5" as the same load. Null when it is not a load
/// from 0 to 999.99.
String? parseLoad(String raw) {
  final text = raw.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(text)) return null;
  return text;
}
