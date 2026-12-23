import 'package:flutter/material.dart';

import '../../core/format/dates.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/secondary_button.dart';
import '../auth/session_controller.dart';
import 'client_week.dart';
import 'history_page.dart';
import 'session_log.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({required this.session, super.key});

  final SessionController session;

  @override
  Widget build(BuildContext context) {
    final centerId = session.centerHeader;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: HistoryList(
        key: ValueKey(centerId),
        onPage: (before) => session.api.history(
          accessToken: session.accessToken ?? '',
          before: before,
          centerId: centerId,
        ),
        onRead: (booking) => session.api.readLog(
          accessToken: session.accessToken ?? '',
          bookingId: booking.id,
          centerId: centerId,
        ),
      ),
    );
  }
}

/// Every finished session, newest first. One opens under its row.
class HistoryList extends StatefulWidget {
  const HistoryList({required this.onPage, required this.onRead, super.key});

  /// Loads the page before an instant. An empty string is the first page.
  final Future<HistoryPage> Function(String before) onPage;
  final Future<SessionLogView> Function(WeekBooking booking) onRead;

  @override
  State<HistoryList> createState() => _HistoryListState();
}

class _HistoryListState extends State<HistoryList> {
  final List<WeekBooking> _bookings = [];
  String _next = '';
  bool _loading = true;
  bool _failed = false;
  String? _openId;
  SessionLogView? _log;
  bool _logFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final page = await widget.onPage(_next);
      if (!mounted) return;
      setState(() {
        _bookings.addAll(page.bookings);
        _next = page.nextBefore;
        _loading = false;
        _failed = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _more() {
    setState(() => _loading = true);
    _load();
  }

  Future<void> _open(WeekBooking booking) async {
    if (_openId == booking.id && !_logFailed) {
      setState(() => _openId = null);
      return;
    }
    setState(() {
      _openId = booking.id;
      _log = null;
      _logFailed = false;
    });
    try {
      final log = await widget.onRead(booking);
      if (mounted && _openId == booking.id) setState(() => _log = log);
    } on Object {
      if (mounted && _openId == booking.id) setState(() => _logFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_bookings.isEmpty) {
      if (_loading) {
        return const Text(
          'Loading sessions',
          style: TextStyle(color: AppColors.muted, fontSize: 14),
        );
      }
      if (_failed) {
        return Column(
          children: [
            const EmptyState(
              title: 'Sessions did not load',
              message: 'Your history is safe. Check the connection.',
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Try again', onPressed: _more),
          ],
        );
      }
      return const EmptyState(
        title: 'No sessions yet',
        message: 'A finished hour shows its note, sets, and load here.',
      );
    }
    return ListView(
      children: [
        for (final booking in _bookings) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              '${booking.day}  ${booking.time}',
              style: const TextStyle(color: AppColors.paper, fontSize: 16),
            ),
            subtitle: Text(
              booking.title,
              style: const TextStyle(color: AppColors.muted, fontSize: 14),
            ),
            onTap: () => _open(booking),
          ),
          if (_openId == booking.id) _detail(),
        ],
        if (_failed)
          const Text(
            'Older sessions did not load.',
            style: TextStyle(color: AppColors.clay, fontSize: 14),
          ),
        if (_next.isNotEmpty)
          SecondaryButton(
            label: _loading ? 'Loading' : 'Older sessions',
            onPressed: _loading ? null : _more,
          ),
      ],
    );
  }

  Widget _detail() {
    final log = _log;
    const quiet = TextStyle(color: AppColors.muted, fontSize: 14);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_logFailed)
            const Text('This log did not load. Tap to try again.', style: quiet)
          else if (log == null)
            const Text('Loading the log', style: quiet)
          else ...[
            if (log.note.isNotEmpty)
              Text(
                log.note,
                style: const TextStyle(color: AppColors.paper, fontSize: 18),
              ),
            for (final line in log.lines) Text(line, style: quiet),
            Text('Saved ${momentLabel(log.updatedAt)}', style: quiet),
          ],
        ],
      ),
    );
  }
}
