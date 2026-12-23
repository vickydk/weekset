import '../../../core/format/dates.dart';

/// One change of a client's sessions. [left] is the balance after it.
class BalanceEntry {
  const BalanceEntry({
    required this.id,
    required this.delta,
    required this.reason,
    required this.left,
    this.note = '',
    this.sessionStartsAt = '',
    this.createdAt = '',
  });

  final String id;
  final int delta;
  final String reason;
  final int left;
  final String note;

  /// Empty when the change is not about one session.
  final String sessionStartsAt;
  final String createdAt;

  String get label => switch (reason) {
    'opening' => 'Starting balance',
    'added' => 'Sessions added',
    'completed' => 'Session completed',
    'no_show' => 'No-show',
    'late_cancelled' => 'Late cancel',
    'waived' => 'Session given back',
    'correction' => 'Correction',
    _ => 'Change',
  };

  String get change => delta > 0 ? '+$delta' : '$delta';

  /// The session's own time, or when the change was entered.
  String get when =>
      momentLabel(sessionStartsAt.isEmpty ? createdAt : sessionStartsAt);

  factory BalanceEntry.fromJson(Map<String, dynamic> json) {
    return BalanceEntry(
      id: json['id'] as String? ?? '',
      delta: json['delta'] as int? ?? 0,
      reason: json['reason'] as String? ?? '',
      left: json['left'] as int? ?? 0,
      note: json['note'] as String? ?? '',
      sessionStartsAt: json['session_starts_at'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

/// The sessions a client has left, and how they got there. It holds no price.
class SessionBalance {
  const SessionBalance({
    required this.started,
    required this.left,
    this.validUntil = '',
    this.entries = const [],
  });

  /// False until the PT enters the first number.
  final bool started;
  final int left;

  /// "2027-03-31", or empty.
  final String validUntil;
  final List<BalanceEntry> entries;

  String get leftLabel {
    if (left < 0) return left == -1 ? '1 session owed' : '${-left} sessions owed';
    return left == 1 ? '1 session left' : '$left sessions left';
  }

  String get validLabel {
    final day = DateTime.tryParse(validUntil);
    return day == null ? '' : 'Valid until ${dayLabel(day)} ${day.year}';
  }

  factory SessionBalance.fromJson(Map<String, dynamic> json) {
    return SessionBalance(
      started: json['started'] as bool? ?? false,
      left: json['left'] as int? ?? 0,
      validUntil: json['valid_until'] as String? ?? '',
      entries: [
        for (final raw in json['entries'] as List<dynamic>? ?? [])
          BalanceEntry.fromJson(raw as Map<String, dynamic>),
      ],
    );
  }
}
