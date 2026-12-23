import '../../core/network/backend.dart';
import '../../core/widgets/status_chip.dart';
import '../schedule/domain/booking.dart';

/// Something a person has to fix today.
class Attention {
  const Attention({required this.code, this.name = '', this.email = ''});

  /// `client_without_trainer` or `invite_not_accepted`.
  final String code;
  final String name;
  final String email;
}

/// One branch on the center's Today.
class BranchToday {
  const BranchToday({
    required this.name,
    this.sessions = 0,
    this.waiting = 0,
    this.withoutTrainer = 0,
    this.hasManager = true,
  });

  final String name;
  final int sessions;
  final int waiting;
  final int withoutTrainer;
  final bool hasManager;
}

/// One hour, one fixed week, or a move that waits for the trainer.
class HomeRequest {
  const HomeRequest({
    required this.id,
    required this.clientName,
    required this.dates,
    this.seriesId = '',
    this.kind = 'session',
    this.from,
  });

  final String id;
  final String clientName;
  final String seriesId;
  final String kind;

  /// First to last.
  final List<DateTime> dates;

  /// The booked hour, when the client asked to move it.
  final DateTime? from;

  factory HomeRequest.fromJson(Map<String, dynamic> json) {
    final from = json['from'];
    return HomeRequest(
      id: json['id'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      clientName: json['client_name'] as String? ?? '',
      kind: json['kind'] as String? ?? 'session',
      from: from is Map<String, dynamic> ? instant(from['starts_at']) : null,
      dates: [
        for (final row in rowsOf(json, 'dates')) instant(row['starts_at']),
      ]..sort(),
    );
  }
}

/// One session on somebody's Today.
class HomeSession {
  const HomeSession({
    required this.id,
    required this.startsAt,
    required this.clientName,
    required this.trainerName,
    required this.status,
    this.branchName = '',
    this.coming = false,
    this.cover = false,
    this.hasLog = false,
  });

  final String id;
  final DateTime startsAt;
  final String clientName;
  final String trainerName;
  final String branchName;
  final SessionStatus status;
  final bool coming;
  final bool cover;
  final bool hasLog;

  factory HomeSession.fromJson(Map<String, dynamic> json) => HomeSession(
    id: json['id'] as String? ?? '',
    startsAt: instant(json['starts_at']),
    clientName: json['client_name'] as String? ?? '',
    trainerName: json['trainer_name'] as String? ?? '',
    branchName: json['branch_name'] as String? ?? '',
    status: SessionStatus.fromApi(json['status'] as String?),
    coming: json['coming'] as bool? ?? false,
    cover: json['cover'] as bool? ?? false,
    hasLog: json['has_log'] as bool? ?? false,
  );
}

/// Today of any role.
class Home {
  const Home({
    this.sessions = const [],
    this.requests = const [],
    this.attention = const [],
    this.branches = const [],
    this.emptyCode = '',
    this.actionCode = '',
    this.soloCount = 0,
    this.soloFirst = '',
    this.soloFinished = false,
  });

  final List<HomeSession> sessions;
  final List<HomeRequest> requests;
  final List<Attention> attention;
  final List<BranchToday> branches;
  final String emptyCode;
  final String actionCode;
  final int soloCount;
  final String soloFirst;
  final bool soloFinished;

  factory Home.fromJson(Map<String, dynamic> json) {
    final solo = json['solo'] as Map<String, dynamic>? ?? const {};
    return Home(
      emptyCode: json['empty_code'] as String? ?? '',
      actionCode: json['action_code'] as String? ?? '',
      soloCount: solo['count'] as int? ?? 0,
      soloFirst: solo['first'] as String? ?? '',
      soloFinished: solo['finished'] as bool? ?? false,
      sessions: [
        for (final row in rowsOf(json, 'sessions'))
          // A cancelled or declined session is not part of the day.
          if (row['status'] != 'cancelled' && row['status'] != 'declined')
            HomeSession.fromJson(row),
      ],
      requests: [
        for (final row in rowsOf(json, 'requests')) HomeRequest.fromJson(row),
      ],
      attention: [
        for (final row in rowsOf(json, 'attention'))
          Attention(
            code: row['code'] as String? ?? '',
            name:
                (row['params'] as Map<String, dynamic>?)?['name'] as String? ??
                '',
            email:
                (row['params'] as Map<String, dynamic>?)?['email'] as String? ??
                '',
          ),
      ],
      branches: [
        for (final row in rowsOf(json, 'branches'))
          BranchToday(
            name: row['name'] as String? ?? '',
            sessions: row['sessions_today'] as int? ?? 0,
            waiting: row['requests_waiting'] as int? ?? 0,
            withoutTrainer: row['clients_without_pt'] as int? ?? 0,
            hasManager: row['has_manager'] as bool? ?? true,
          ),
      ],
    );
  }
}

Future<Home> loadHome(Backend api) async =>
    Home.fromJson(await api.get('/v1/home'));
