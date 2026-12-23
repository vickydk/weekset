import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../auth/session_controller.dart';
import 'add_hours_dialog.dart';
import 'availability_week.dart';
import 'client_week.dart';
import 'trainer_session_actions.dart';

/// How far ahead the PT sees. A clock change can add an hour to 14 days, which
/// is more than the API returns at once.
const _days = 13;

/// Loads the PT's booked sessions and hours, and lets them add or close one.
class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({required this.session, super.key});

  final SessionController session;

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  AvailabilityPage? _page;
  List<WeekBooking> _sessions = const [];
  String? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final token = widget.session.accessToken;
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final now = DateTime.now();
    // From this morning, so a session that is over still shows today.
    final morning = DateTime(now.year, now.month, now.day);
    final end = DateTime(now.year, now.month, now.day + _days);
    try {
      final page = await widget.session.api.availability(
        accessToken: token,
        from: _rfc3339(now),
        to: _rfc3339(end),
        centerId: widget.session.centerHeader,
      );
      final sessions = await widget.session.api.bookings(
        accessToken: widget.session.accessToken ?? token,
        from: _rfc3339(morning),
        to: _rfc3339(end),
        centerId: widget.session.centerHeader,
      );
      if (!mounted) return;
      setState(() {
        _page = page;
        _sessions = sessions;
        _loading = false;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  Future<void> _add() async {
    final existing = _page?.template ?? const <TemplateWindow>[];
    final added = await showDialog<TemplateWindow>(
      context: context,
      builder: (context) => AddHoursDialog(existing: existing),
    );
    final token = widget.session.accessToken;
    if (added == null || token == null) return;
    final windows = [...existing, added];
    try {
      await widget.session.api.replaceTemplate(
        accessToken: token,
        windows: windows,
        centerId: widget.session.centerHeader,
      );
      await _load();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  Future<void> _act(WeekBooking booking, SessionAction action) async {
    await runSessionAction(
      context,
      session: widget.session,
      bookingId: booking.id,
      clientName: booking.clientName,
      action: action,
    );
    if (mounted) await _load();
  }

  Future<void> _toggle(HourSlot hour) async {
    final token = widget.session.accessToken;
    if (token == null) return;
    try {
      if (hour.open && hour.startsAt != null && hour.endsAt != null) {
        await widget.session.api.closeHour(
          accessToken: token,
          startsAt: hour.startsAt!,
          endsAt: hour.endsAt!,
          centerId: widget.session.centerHeader,
        );
      } else if (hour.id != null) {
        await widget.session.api.reopenHour(
          accessToken: token,
          id: hour.id!,
          centerId: widget.session.centerHeader,
        );
      }
      await _load();
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.clay),
              ),
            ),
          Expanded(
            child: _loading
                ? const SizedBox.shrink()
                : AvailabilityWeek(
                    hours: page?.hours ?? const [],
                    sessions: _sessions,
                    onAdd: _add,
                    onToggle: _toggle,
                    onAction: _act,
                  ),
          ),
        ],
      ),
    );
  }
}

String _rfc3339(DateTime time) {
  final utc = time.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}T${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)}Z';
}
