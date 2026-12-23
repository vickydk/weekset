/// The PT's rule for a session that is missed. It applies to sessions that end
/// from now on.
class SessionPolicy {
  const SessionPolicy({
    required this.cutoffHours,
    required this.lateCancelCounts,
    required this.noShowCounts,
  });

  final int cutoffHours;
  final bool lateCancelCounts;
  final bool noShowCounts;

  factory SessionPolicy.fromJson(Map<String, dynamic> json) {
    return SessionPolicy(
      cutoffHours: json['cancel_cutoff_hours'] as int? ?? 12,
      lateCancelCounts: json['late_cancel_counts'] as bool? ?? true,
      noShowCounts: json['no_show_counts'] as bool? ?? true,
    );
  }

  Map<String, Object> toJson() => {
    'cancel_cutoff_hours': cutoffHours,
    'late_cancel_counts': lateCancelCounts,
    'no_show_counts': noShowCounts,
  };

  /// The rule in the client's words.
  String get summary {
    final cancel = cutoffHours == 0
        ? 'You can cancel until the session starts.'
        : 'Cancel at least $cutoffHours hours before a session. '
              'A later cancel ${lateCancelCounts ? 'counts' : 'does not count'}.';
    return '$cancel A no-show ${noShowCounts ? 'counts' : 'does not count'}.';
  }
}
