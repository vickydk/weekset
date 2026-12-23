import '../../../core/format/dates.dart';
import '../../../core/network/backend.dart';
import '../../../core/widgets/status_chip.dart';

/// Another hour the client asked for. The trainer has not answered yet.
class PendingMove {
  const PendingMove({
    required this.startsAt,
    required this.endsAt,
    required this.expiresAt,
    this.askedInTime = true,
  });

  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime expiresAt;

  /// Asked before the cancel limit. Then a cancel is free until the answer.
  final bool askedInTime;
}

/// One session, in the phone's time.
class Booking {
  const Booking({
    required this.id,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    this.clientName = '',
    this.trainerName = '',
    this.clientId = '',
    this.trainerId = '',
    this.seriesId = '',
    this.hasLog = false,
    this.counts,
    this.byTrainer = false,
    this.coming = false,
    this.cutoffHours = 12,
    this.move,
    this.cover = false,
    this.coverFor = '',
    this.coverConsent,
  });

  final String id;
  final DateTime startsAt;
  final DateTime endsAt;
  final SessionStatus status;
  final String clientName;
  final String trainerName;
  final String clientId;
  final String trainerId;
  final String seriesId;
  final bool hasLog;

  /// Whether it used a session. Null until the session ended.
  final bool? counts;
  final bool byTrainer;
  final bool coming;
  final int cutoffHours;
  final PendingMove? move;

  /// Another trainer takes this session once.
  final bool cover;
  final String coverFor;
  final bool? coverConsent;

  String get time => hourOf(startsAt);

  /// A session that is still ahead of its end.
  bool get isOpen =>
      status == SessionStatus.requested || status == SessionStatus.confirmed;

  /// The last moment to cancel for free.
  DateTime get deadline => startsAt.subtract(Duration(hours: cutoffHours));

  bool isLate(DateTime now) => !now.isBefore(deadline);
  bool hasStarted(DateTime now) => !now.isBefore(startsAt);

  factory Booking.fromJson(Map<String, dynamic> json) {
    final move = json['pending_move'];
    return Booking(
      id: json['id'] as String? ?? '',
      startsAt: instant(json['starts_at']),
      endsAt: instant(json['ends_at']),
      status: SessionStatus.fromApi(json['status'] as String?),
      clientName: json['client_name'] as String? ?? '',
      trainerName: json['trainer_name'] as String? ?? '',
      clientId: json['client_user_id'] as String? ?? '',
      trainerId: json['trainer_user_id'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      hasLog: json['has_log'] as bool? ?? false,
      counts: json['counts_session'] as bool?,
      byTrainer: json['cancelled_by_trainer'] as bool? ?? false,
      coming: (json['client_confirmed_at'] as String? ?? '').isNotEmpty,
      cutoffHours: json['cancel_cutoff_hours'] as int? ?? 12,
      move: move is Map<String, dynamic>
          ? PendingMove(
              startsAt: instant(move['starts_at']),
              endsAt: instant(move['ends_at']),
              expiresAt: instant(move['expires_at']),
              askedInTime: move['asked_in_time'] as bool? ?? true,
            )
          : null,
      cover: json['cover'] as bool? ?? false,
      coverFor: json['cover_for_name'] as String? ?? '',
      coverConsent: json['cover_consent'] as bool?,
    );
  }
}

/// An instant from the API in the phone's time. A broken one is far in the past.
DateTime instant(Object? raw) =>
    DateTime.tryParse('${raw ?? ''}')?.toLocal() ?? DateTime(1970);

/// The API answers at most fourteen days at once.
Future<List<Booking>> loadBookings(
  Backend api,
  DateTime from,
  DateTime to,
) async {
  final json = await api.get(
    '/v1/bookings?from=${stamp(from)}&to=${stamp(to)}',
  );
  return [for (final row in rowsOf(json, 'bookings')) Booking.fromJson(row)]
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
}

Future<Booking> loadBooking(Backend api, String id) async =>
    Booking.fromJson(await api.get('/v1/bookings/$id'));
