import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../schedule/domain/booking.dart';

/// One change of a client's sessions, and the number left after it.
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.delta,
    required this.reason,
    required this.left,
    required this.createdAt,
    this.sessionAt,
    this.actorName = '',
    this.note = '',
    this.clientNote = '',
  });

  final String id;
  final int delta;
  final String reason;
  final int left;
  final DateTime createdAt;
  final DateTime? sessionAt;
  final String actorName;

  /// Why the trainer corrected the number.
  final String note;

  /// What the client wrote when they reported this row.
  final String clientNote;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    final session = json['session_starts_at'] as String? ?? '';
    return LedgerEntry(
      id: json['id'] as String? ?? '',
      delta: json['delta'] as int? ?? 0,
      reason: json['reason'] as String? ?? '',
      left: json['left'] as int? ?? 0,
      createdAt: instant(json['created_at']),
      sessionAt: session.isEmpty ? null : instant(session),
      actorName: json['actor_name'] as String? ?? '',
      note: json['note'] as String? ?? '',
      clientNote: json['client_note'] as String? ?? '',
    );
  }
}

/// The sessions a client has left. Nobody counts until [started].
class Balance {
  const Balance({
    this.started = false,
    this.left = 0,
    this.validUntil = '',
    this.entries = const [],
  });

  final bool started;
  final int left;

  /// A date, or empty. It is information only and takes no session away.
  final String validUntil;

  /// Newest first.
  final List<LedgerEntry> entries;

  bool get isLow => started && left >= 0 && left <= 2;

  /// Changes with every new row, so a closed notice comes back after one.
  String get version => entries.isEmpty ? '' : entries.first.id;

  factory Balance.fromJson(Map<String, dynamic> json) => Balance(
    started: json['started'] as bool? ?? false,
    left: json['left'] as int? ?? 0,
    validUntil: json['valid_until'] as String? ?? '',
    entries: [
      for (final row in rowsOf(json, 'entries')) LedgerEntry.fromJson(row),
    ],
  );
}

/// "6 sessions left", "1 session over" or "Not counted yet".
String balanceTitle(AppLocalizations l10n, Balance balance) => !balance.started
    ? l10n.notCounted
    : balance.left < 0
    ? l10n.sessionsOver(-balance.left)
    : l10n.sessionsLeft(balance.left);

String reasonWord(AppLocalizations l10n, String reason) => switch (reason) {
  'opening' => l10n.reasonOpening,
  'added' => l10n.reasonAdded,
  'completed' => l10n.statusCompleted,
  'no_show' => l10n.statusNoShow,
  'late_cancel' || 'late_cancelled' => l10n.statusLateCancel,
  'waived' => l10n.reasonWaived,
  'correction' => l10n.reasonCorrection,
  _ => l10n.reasonOther,
};

/// "5 left", or "1 over", for the end of a row.
String leftText(AppLocalizations l10n, int left) =>
    left < 0 ? l10n.shortOver(-left) : l10n.shortLeft(left);
