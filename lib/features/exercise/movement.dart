import '../../core/network/backend.dart';

/// One movement of the library. The loop and the tip stay empty until a trainer
/// approved them.
class Movement {
  const Movement({
    required this.slug,
    required this.name,
    this.loopUrl = '',
    this.posterUrl = '',
    this.cueEn = '',
    this.cueId = '',
  });

  final String slug;
  final String name;
  final String loopUrl;
  final String posterUrl;
  final String cueEn;
  final String cueId;

  /// A page only plays a file it can fetch safely.
  bool get hasLoop => loopUrl.startsWith('https://');
  bool get hasPoster => posterUrl.startsWith('https://');

  String cue(String language) => language == 'id' ? cueId : cueEn;

  factory Movement.fromJson(Map<String, dynamic> json) {
    final cue = json['cue'] as Map<String, dynamic>? ?? const {};
    return Movement(
      slug: json['slug'] as String? ?? '',
      name: titled(json['name'] as String? ?? ''),
      loopUrl: json['loop_url'] as String? ?? '',
      posterUrl: json['poster_url'] as String? ?? '',
      cueEn: cue['en'] as String? ?? '',
      cueId: cue['id'] as String? ?? '',
    );
  }
}

/// "Back squat" from "back squat".
String titled(String name) =>
    name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);

Future<List<Movement>> loadMovements(Backend api) async => [
  for (final row in rowsOf(await api.get('/v1/exercises'), 'exercises'))
    Movement.fromJson(row),
];
