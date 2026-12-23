import '../../core/network/backend.dart';
import '../schedule/domain/booking.dart';

/// One exercise across every log.
class ExerciseProgress {
  const ExerciseProgress({
    required this.key,
    required this.name,
    required this.sessions,
    required this.last,
    required this.best,
    required this.lastDate,
    this.points = const [],
  });

  final String key;
  final String name;
  final int sessions;

  /// Kilograms, written with a dot.
  final String last;
  final String best;
  final DateTime lastDate;

  /// Oldest first.
  final List<ProgressPoint> points;

  factory ExerciseProgress.fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    return ExerciseProgress(
      key: json['exercise_key'] as String? ?? '',
      name: name.isEmpty ? '' : name[0].toUpperCase() + name.substring(1),
      sessions: json['sessions'] as int? ?? 0,
      last: '${json['last_load'] ?? ''}',
      best: '${json['best_load'] ?? ''}',
      lastDate: instant(json['last_date']),
      points: [
        for (final row in rowsOf(json, 'points'))
          ProgressPoint(
            date: instant(row['date']),
            load: '${row['load'] ?? ''}',
            reps: row['reps'] as int? ?? 0,
            solo: row['solo'] as bool? ?? false,
          ),
      ]..sort((a, b) => a.date.compareTo(b.date)),
    );
  }
}

class ProgressPoint {
  const ProgressPoint({
    required this.date,
    required this.load,
    this.reps = 0,
    this.solo = false,
  });

  final DateTime date;
  final String load;
  final int reps;
  final bool solo;

  double get kilos => double.tryParse(load) ?? 0;
}

/// A trend needs this many sessions to mean anything.
const trendAfter = 3;

/// "+2.5" and "−5". Empty when nothing changed.
String loadChange(double before, double after) {
  final change = after - before;
  if (change == 0) return '';
  final text = change
      .abs()
      .toStringAsFixed(2)
      .replaceFirst(RegExp(r'\.?0+$'), '');
  return change < 0 ? '−$text' : '+$text';
}
