import 'package:flutter/material.dart';

import '../../core/format/dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/session_card.dart';
import '../../core/widgets/status_chip.dart';
import 'availability_week.dart';

/// A booking on the client's week.
class WeekBooking {
  const WeekBooking({
    required this.id,
    required this.time,
    required this.title,
    required this.status,
    required this.startsAt,
    required this.endsAt,
    this.seriesId = '',
    this.clientName = '',
    this.counts = false,
    this.cancelledByTrainer = false,
  });

  final String id;
  final String time;
  final String title;
  final SessionStatus status;
  final String startsAt;
  final String endsAt;
  final String seriesId;
  final String clientName;

  /// A missed or finished session that counts.
  final bool counts;
  final bool cancelledByTrainer;

  String get day => dayLabelOf(startsAt);

  /// A session that can still be cancelled.
  bool get isOpen =>
      status == SessionStatus.requested || status == SessionStatus.confirmed;

  factory WeekBooking.fromJson(Map<String, dynamic> json) {
    final client = json['client_name'] as String? ?? '';
    final trainer = json['trainer_name'] as String? ?? '';
    final title = client.isNotEmpty && trainer.isNotEmpty
        ? '$client · $trainer'
        : (trainer.isNotEmpty ? trainer : 'Session');
    return WeekBooking(
      id: json['id'] as String? ?? '',
      time: _clock(json['starts_at'] as String? ?? ''),
      title: title,
      status: SessionStatus.fromApi(json['status'] as String?),
      startsAt: json['starts_at'] as String? ?? '',
      endsAt: json['ends_at'] as String? ?? '',
      seriesId: json['series_id'] as String? ?? '',
      clientName: client,
      counts: json['counts_session'] as bool? ?? false,
      cancelledByTrainer: json['cancelled_by_trainer'] as bool? ?? false,
    );
  }
}

String _clock(String iso) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  final local = parsed.toLocal();
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// The client's sessions, the open hours to request, and what is over.
class ClientWeek extends StatelessWidget {
  const ClientWeek({
    required this.open,
    required this.bookings,
    this.onRequest,
    this.onRepeat,
    this.onCancel,
    super.key,
  });

  final List<HourSlot> open;
  final List<WeekBooking> bookings;
  final ValueChanged<HourSlot>? onRequest;
  final ValueChanged<HourSlot>? onRepeat;

  /// Cancels one session, or one date of a fixed week.
  final ValueChanged<WeekBooking>? onCancel;

  @override
  Widget build(BuildContext context) {
    // A session the client cancelled needs nothing more. One the PT cancelled
    // stays, so nobody comes for nothing.
    final shown = [
      for (final booking in bookings)
        if (booking.status != SessionStatus.cancelled ||
            booking.cancelledByTrainer)
          booking,
    ];
    if (open.isEmpty && shown.isEmpty) {
      return const EmptyState(
        title: 'No open hours',
        message: 'When your PT publishes an hour, it shows up here.',
      );
    }
    return ListView(
      children: [
        // What the client has comes before what they could still request.
        for (final booking in shown)
          if (booking.isOpen || booking.cancelledByTrainer) _booking(booking),
        for (final hour in open)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onRequest == null ? null : () => onRequest!(hour),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hour.day.isNotEmpty)
                        Text(
                          hour.day,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 14,
                          ),
                        ),
                      Text(
                        hour.time,
                        style: const TextStyle(
                          color: AppColors.paper,
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Open',
                        style: TextStyle(color: AppColors.muted, fontSize: 14),
                      ),
                      if (onRepeat != null)
                        TextButton(
                          onPressed: () => onRepeat!(hour),
                          child: const Text('Repeat for 8 weeks'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        for (final booking in shown)
          if (!booking.isOpen && !booking.cancelledByTrainer)
            _booking(booking),
      ],
    );
  }

  Widget _booking(WeekBooking booking) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SessionCard(
            time: booking.time,
            title: booking.day.isEmpty
                ? booking.title
                : '${booking.day} · ${booking.title}',
            status: booking.status,
          ),
          if (booking.cancelledByTrainer)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text(
                'Your PT cancelled this session.',
                style: TextStyle(color: AppColors.clay, fontSize: 14),
              ),
            ),
          if (onCancel != null && booking.isOpen)
            TextButton(
              onPressed: () => onCancel!(booking),
              child: Text(
                booking.seriesId.isNotEmpty
                    ? 'Skip this date'
                    : booking.status == SessionStatus.requested
                    ? 'Cancel request'
                    : 'Cancel session',
              ),
            ),
        ],
      ),
    );
  }
}
