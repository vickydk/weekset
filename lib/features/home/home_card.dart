import 'package:flutter/material.dart';

import '../../core/format/dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/status_chip.dart';
import '../balance/domain/session_balance.dart';
import '../balance/presentation/balance_card.dart';
import '../schedule/trainer_session_actions.dart';

/// The first tab. Workout notes, sets, reps, and load are not on this card.
class HomeCard {
  const HomeCard({
    required this.question,
    required this.centerName,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.primaryAction,
    this.branchName = '',
    this.sessions = const [],
    this.attention = const [],
    this.requests,
    this.solo,
  });

  final String question;
  final String centerName;
  final String branchName;
  final String emptyTitle;
  final String emptyMessage;
  final String primaryAction;
  final List<HomeSession> sessions;
  final List<String> attention;

  /// Hours that wait for this PT, on any day ahead. Null for other roles.
  final List<HomeRequest>? requests;
  final SoloDay? solo;

  bool get isEmpty =>
      sessions.isEmpty &&
      attention.isEmpty &&
      (requests ?? const []).isEmpty &&
      emptyTitle.isNotEmpty;

  factory HomeCard.fromJson(Map<String, dynamic> json) {
    final sessions = json['sessions'] as List<dynamic>? ?? const [];
    final attention = json['attention'] as List<dynamic>? ?? const [];
    return HomeCard(
      question: json['question'] as String? ?? '',
      centerName: json['center_name'] as String? ?? '',
      branchName: json['branch_name'] as String? ?? '',
      emptyTitle: json['empty_title'] as String? ?? '',
      emptyMessage: json['empty_message'] as String? ?? '',
      primaryAction: json['primary_action'] as String? ?? '',
      sessions: sessions
          .map((row) => HomeSession.fromJson(row as Map<String, dynamic>))
          .toList(),
      attention: attention
          .map((row) => (row as Map<String, dynamic>)['label'] as String? ?? '')
          .where((label) => label.isNotEmpty)
          .toList(),
      requests: json['requests'] is List<dynamic>
          ? [
              for (final row in json['requests'] as List<dynamic>)
                HomeRequest.fromJson(row as Map<String, dynamic>),
            ]
          : null,
      solo: json['solo'] is Map<String, dynamic>
          ? SoloDay.fromJson(json['solo'] as Map<String, dynamic>)
          : null,
    );
  }

  static HomeCard emptyFor(
    String? role, {
    String centerName = '',
    String branchName = '',
  }) {
    return switch (role) {
      'trainer' => HomeCard(
        question: 'Who needs me today?',
        centerName: centerName,
        branchName: branchName,
        emptyTitle: 'No one booked.',
        emptyMessage: 'Set hours',
        primaryAction: 'Set hours',
      ),
      'manager' => HomeCard(
        question: 'What is stuck at this branch?',
        centerName: centerName,
        branchName: branchName,
        emptyTitle: 'No one at this branch yet',
        emptyMessage: 'Invite.',
        primaryAction: 'Invite',
      ),
      'center_admin' => HomeCard(
        question: 'Which branch needs an owner?',
        centerName: centerName,
        branchName: branchName,
        emptyTitle:
            'Invite a manager for ${branchName.isEmpty ? 'this branch' : branchName}.',
        emptyMessage: 'Invite a manager',
        primaryAction: 'Invite a manager',
      ),
      _ => HomeCard(
        question: 'What do I do next?',
        centerName: centerName,
        branchName: branchName,
        emptyTitle: 'No session today',
        emptyMessage: 'See open hours.',
        primaryAction: 'See open hours',
      ),
    };
  }
}

class SoloDay {
  const SoloDay({required this.count, required this.first});

  final int count;
  final String first;

  factory SoloDay.fromJson(Map<String, dynamic> json) {
    return SoloDay(
      count: json['count'] as int? ?? 0,
      first: json['first'] as String? ?? '',
    );
  }
}

/// An hour a client asked for. A fixed week is one request with every date.
class HomeRequest {
  const HomeRequest({
    required this.id,
    required this.title,
    required this.time,
    required this.days,
    this.seriesId = '',
  });

  final String id;
  final String seriesId;
  final String title;
  final String time;
  final List<String> days;

  bool get isFixedWeek => seriesId.isNotEmpty;

  String get when => days.length < 2
      ? days.join()
      : '${days.length} dates, ${days.first} to ${days.last}';

  factory HomeRequest.fromJson(Map<String, dynamic> json) {
    final dates = [
      for (final row in json['dates'] as List<dynamic>? ?? const [])
        row as Map<String, dynamic>,
    ];
    return HomeRequest(
      id: json['id'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      title: json['client_name'] as String? ?? '',
      time: dates.isEmpty ? '' : dates.first['time'] as String? ?? '',
      days: [
        for (final date in dates)
          dayLabel(DateTime.tryParse(date['day'] as String? ?? '')),
      ],
    );
  }
}

class HomeSession {
  const HomeSession({
    required this.time,
    required this.title,
    required this.status,
    this.id = '',
    this.hasLog = false,
    this.startsAt = '',
    this.counts = false,
    this.cancelledByTrainer = false,
  });

  final String id;
  final String time;
  final String title;
  final SessionStatus status;
  final bool hasLog;
  final String startsAt;
  final bool counts;
  final bool cancelledByTrainer;

  bool get canWriteLog => status == SessionStatus.confirmed && !hasLog;
  bool get canEditLog => status == SessionStatus.completed && hasLog;

  factory HomeSession.fromJson(Map<String, dynamic> json) {
    final client = json['client_name'] as String? ?? '';
    final trainer = json['trainer_name'] as String? ?? '';
    return HomeSession(
      id: json['id'] as String? ?? '',
      time: json['time'] as String? ?? '',
      title: client.isEmpty ? trainer : client,
      status: SessionStatus.fromApi(json['status'] as String?),
      hasLog: json['has_log'] as bool? ?? false,
      startsAt: json['starts_at'] as String? ?? '',
      counts: json['counts_session'] as bool? ?? false,
      cancelledByTrainer: json['cancelled_by_trainer'] as bool? ?? false,
    );
  }
}

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({
    required this.card,
    required this.onPrimary,
    this.onDecide,
    this.onLog,
    this.onAction,
    this.balance,
    this.onBalance,
    super.key,
  });

  final HomeCard card;
  final VoidCallback onPrimary;
  final void Function(HomeRequest request, String action)? onDecide;
  final ValueChanged<HomeSession>? onLog;

  /// Set for the PT.
  final void Function(HomeSession session, SessionAction action)? onAction;

  /// The client's sessions left. Null until it loads.
  final SessionBalance? balance;
  final VoidCallback? onBalance;

  @override
  Widget build(BuildContext context) {
    final requests = card.requests ?? const <HomeRequest>[];
    // A waiting hour is already listed as a request. A cancelled one is not
    // part of the day, but a client must see that the PT cancelled.
    final sessions = [
      for (final session in card.sessions)
        if ((session.status != SessionStatus.cancelled ||
                (card.requests == null && session.cancelledByTrainer)) &&
            (card.requests == null ||
                session.status != SessionStatus.requested))
          session,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Text(
          card.question,
          style: const TextStyle(
            color: AppColors.paper,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        if (balance != null && balance!.started) ...[
          BalanceCard(balance: balance!, onOpen: onBalance),
          const SizedBox(height: 16),
        ],
        if (card.solo != null) ...[
          Text(
            card.solo!.first,
            style: const TextStyle(
              color: AppColors.paper,
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${card.solo!.count} movements',
            style: const TextStyle(color: AppColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 16),
        ],
        if (card.attention.isNotEmpty)
          for (final label in card.attention)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                label,
                style: const TextStyle(color: AppColors.paper, fontSize: 16),
              ),
            ),
        if (sessions.isEmpty && card.emptyTitle.isNotEmpty)
          EmptyState(title: card.emptyTitle, message: card.emptyMessage),
        for (final session in sessions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      session.time,
                      style: const TextStyle(
                        color: AppColors.paper,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        session.title,
                        style: const TextStyle(
                          color: AppColors.paper,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    StatusChip(status: session.status),
                  ],
                ),
                Wrap(
                  children: [
                    if (onLog != null &&
                        (session.canWriteLog || session.canEditLog))
                      TextButton(
                        onPressed: () => onLog!(session),
                        child: Text(
                          session.canEditLog ? 'Edit the log' : 'Write the log',
                        ),
                      ),
                    if (onAction != null)
                      for (final action in actionsFor(
                        status: session.status,
                        startsAt: session.startsAt,
                        counts: session.counts,
                      ))
                        TextButton(
                          onPressed: () => onAction!(session, action),
                          child: Text(action.label),
                        ),
                  ],
                ),
              ],
            ),
          ),
        // Requests can be for any day ahead, so they are not part of today.
        if (requests.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Waiting for your answer',
            style: TextStyle(
              color: AppColors.paper,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          for (final request in requests)
            _RequestRow(request: request, onDecide: onDecide),
        ],
        const SizedBox(height: 16),
        PrimaryButton(label: card.primaryAction, onPressed: onPrimary),
      ],
    );
  }
}

class _RequestRow extends StatelessWidget {
  const _RequestRow({required this.request, required this.onDecide});

  final HomeRequest request;
  final void Function(HomeRequest request, String action)? onDecide;

  @override
  Widget build(BuildContext context) {
    final all = request.isFixedWeek ? ' all' : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request.when,
            style: const TextStyle(color: AppColors.paper, fontSize: 16),
          ),
          Row(
            children: [
              Text(
                request.time,
                style: const TextStyle(
                  color: AppColors.paper,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  request.title,
                  style: const TextStyle(color: AppColors.paper, fontSize: 16),
                ),
              ),
              const StatusChip(status: SessionStatus.requested),
            ],
          ),
          if (onDecide != null)
            Wrap(
              children: [
                TextButton(
                  onPressed: () => onDecide!(request, 'confirm'),
                  child: Text('Confirm$all'),
                ),
                TextButton(
                  onPressed: () => onDecide!(request, 'decline'),
                  child: Text('Decline$all'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
