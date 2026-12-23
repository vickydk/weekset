import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/network/backend.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../balance/client_balance.dart';
import '../balance/trainer_balance.dart';
import '../clients/client_page.dart';
import '../clients/clients_tab.dart';
import '../schedule/client/session_page.dart';
import '../schedule/domain/booking.dart';
import '../schedule/trainer/trainer_session.dart';
import '../solo/solo_result.dart';

/// One change that a person should know about.
class Notice {
  const Notice({
    required this.id,
    required this.kind,
    required this.createdAt,
    this.bookingId = '',
    this.clientId = '',
    this.read = false,
  });

  final String id;
  final String kind;
  final DateTime createdAt;
  final String bookingId;
  final String clientId;
  final bool read;

  factory Notice.fromJson(Map<String, dynamic> json) => Notice(
    id: json['id'] as String? ?? '',
    kind: json['kind'] as String? ?? '',
    createdAt: instant(json['created_at']),
    bookingId: json['booking_id'] as String? ?? '',
    clientId: json['client_user_id'] as String? ?? '',
    read: json['read'] as bool? ?? false,
  );
}

Future<List<Notice>> loadNotices(Backend api) async => [
  for (final row in rowsOf(await api.get('/v1/notifications'), 'notifications'))
    Notice.fromJson(row),
];

/// The words for one kind of notice.
String noticeText(AppLocalizations l10n, String kind) => switch (kind) {
  'requested' => l10n.noticeRequested,
  'series_requested' => l10n.noticeSeriesRequested,
  'moved' => l10n.noticeMoved,
  'move_requested' => l10n.noticeMoveRequested,
  'move_confirmed' => l10n.noticeMoveConfirmed,
  'move_declined' => l10n.noticeMoveDeclined,
  'move_dropped' => l10n.noticeMoveDropped,
  'confirmed' => l10n.noticeConfirmed,
  'declined' => l10n.noticeDeclined,
  'series_confirmed' => l10n.noticeSeriesConfirmed,
  'series_declined' => l10n.noticeSeriesDeclined,
  'series_cancelled' => l10n.noticeSeriesCancelled,
  'cancelled' => l10n.noticeCancelled,
  'late_cancelled' => l10n.noticeLateCancelled,
  'no_show' => l10n.noticeNoShow,
  'waived' => l10n.noticeWaived,
  'trainer_changed' => l10n.noticeTrainerChanged,
  'trainer_assigned' => l10n.noticeTrainerAssigned,
  'trainer_left' => l10n.noticeTrainerLeft,
  'client_assigned' => l10n.noticeClientAssigned,
  'cover_assigned' => l10n.noticeCoverAssigned,
  'cover_arranged' => l10n.noticeCoverArranged,
  'cover_ended' => l10n.noticeCoverEnded,
  'cover_returned' => l10n.noticeCoverReturned,
  'cover_answered' => l10n.noticeCoverAnswered,
  'balance_low' => l10n.noticeBalanceLow,
  'balance_until' => l10n.noticeBalanceUntil,
  'balance_report' => l10n.noticeBalanceReport,
  'solo_done' => l10n.noticeSoloDone,
  _ => l10n.noticeOther,
};

/// Everything that changed, newest first. A row opens what it is about.
class InboxPage extends StatelessWidget {
  const InboxPage({required this.desk, super.key});

  final Desk desk;

  bool get _isTrainer => desk.membership.role == 'trainer';

  Future<(List<Notice>, Map<String, Booking>, Map<String, String>)>
  _load() async {
    final now = desk.now();
    final (notices, bookings, clients) = await (
      loadNotices(desk.api),
      loadBookings(
        desk.api,
        now.subtract(const Duration(days: 2)),
        now.add(const Duration(days: 12)),
      ),
      _isTrainer
          ? loadClients(desk.api)
          : Future.value(const <ClientSummary>[]),
    ).wait;
    return (
      notices,
      {for (final booking in bookings) booking.id: booking},
      {for (final client in clients) client.id: client.name},
    );
  }

  Future<void> _open(
    BuildContext context,
    Notice notice,
    String clientName,
    Future<void> Function() reload,
  ) async {
    if (!notice.read) {
      try {
        await desk.api.post('/v1/notifications/${notice.id}/read');
      } on Object {
        // It stays marked as new.
      }
    }
    if (!context.mounted) return;
    final page = _page(notice, clientName);
    if (page != null) await open<void>(context, page);
    await reload();
    desk.changes.ring();
  }

  Widget? _page(Notice notice, String clientName) {
    final client = notice.clientId;
    if (_isTrainer && client.isNotEmpty) {
      switch (notice.kind) {
        case 'balance_report':
          return MistakeNotePage(desk: desk, clientId: client);
        case 'balance_low' || 'balance_until':
          return LowBalancePage(desk: desk, clientId: client);
        case 'solo_done':
          return SoloResultPage(
            desk: desk,
            clientId: client,
            date: notice.createdAt,
          );
        case 'client_assigned':
          return ClientPage(desk: desk, clientId: client, name: clientName);
      }
    }
    if (!_isTrainer && notice.kind.startsWith('balance_')) {
      return Builder(
        builder: (context) => ClientBalancePage(
          desk: desk,
          trainerName: context.l10n.yourTrainer,
        ),
      );
    }
    if (notice.bookingId.isEmpty) return null;
    return SessionById(
      desk: desk,
      id: notice.bookingId,
      builder: (booking) => _isTrainer
          ? TrainerSessionPage(desk: desk, booking: booking)
          : SessionPage(desk: desk, booking: booking, notice: notice.kind),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Loader(
      load: _load,
      builder: (context, data, reload) {
        final (notices, bookings, clients) = data;
        if (notices.isEmpty) {
          return PageFrame(
            title: l10n.noUpdates,
            lead: _isTrainer ? l10n.noUpdatesTrainer : l10n.noUpdatesClient,
          );
        }
        return PageFrame(
          title: l10n.updates,
          lead: l10n.updatesLead,
          onRefresh: reload,
          children: [
            for (final notice in notices)
              _row(
                context,
                notice,
                bookings[notice.bookingId],
                clients[notice.clientId] ?? '',
                reload,
              ),
          ],
        );
      },
    );
  }

  Widget _row(
    BuildContext context,
    Notice notice,
    Booking? booking,
    String clientName,
    Future<void> Function() reload,
  ) {
    final l10n = context.l10n;
    final dates = context.dates;
    final note = notice.read
        ? null
        : RowNote(l10n.isNew, color: AppColors.lime);
    void tap() => _open(context, notice, clientName, reload);
    if (booking == null) {
      return LinkRow(
        title: noticeText(l10n, notice.kind),
        sub: [
          if (clientName.isNotEmpty) clientName,
          dates.moment(notice.createdAt),
        ].join(', '),
        trailing: note,
        onTap: tap,
      );
    }
    return RecordRow(
      lead: booking.time,
      title: noticeText(l10n, notice.kind),
      sub:
          '${dates.day(booking.startsAt)}, '
          '${_isTrainer ? booking.clientName : booking.trainerName}',
      trailing: note,
      onTap: tap,
    );
  }
}
