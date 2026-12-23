import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';

/// When a cancel is free, and what uses a session. It is copied onto every
/// session when it is booked, so a change never touches an older one.
class SessionRules {
  const SessionRules({
    this.cutoffHours = 12,
    this.lateCounts = true,
    this.noShowCounts = true,
  });

  final int cutoffHours;
  final bool lateCounts;
  final bool noShowCounts;

  factory SessionRules.fromJson(Map<String, dynamic> json) => SessionRules(
    cutoffHours: json['cancel_cutoff_hours'] as int? ?? 12,
    lateCounts: json['late_cancel_counts'] as bool? ?? true,
    noShowCounts: json['no_show_counts'] as bool? ?? true,
  );

  /// The rule in the client's words.
  String words(AppLocalizations l10n) => [
    l10n.ruleCancelBy(cutoffHours),
    if (cutoffHours > 0) lateCounts ? l10n.ruleLateCounts : l10n.ruleLateFree,
    noShowCounts ? l10n.ruleNoShowCounts : l10n.ruleNoShowFree,
  ].join(' ');
}

/// The trainer's own rule, or the rule of the client's trainer. Null when it
/// did not load: the page around it is still worth reading.
Future<SessionRules?> loadRules(Backend api) async {
  try {
    return SessionRules.fromJson(await api.get('/v1/session-policy'));
  } on Object {
    return null;
  }
}
