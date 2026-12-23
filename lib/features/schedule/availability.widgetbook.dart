import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/status_chip.dart';
import 'add_hours_dialog.dart';
import 'availability_week.dart';
import 'cancel_session_dialog.dart';
import 'client_week.dart';

WidgetbookFolder availabilityFolder() {
  return WidgetbookFolder(
    name: 'Availability',
    children: [
      WidgetbookComponent(
        name: 'Week',
        useCases: [
          WidgetbookUseCase(name: 'empty template', builder: _empty),
          WidgetbookUseCase(name: 'open week', builder: _open),
          WidgetbookUseCase(name: 'one hour closed', builder: _closed),
          WidgetbookUseCase(name: 'booked sessions', builder: _booked),
        ],
      ),
      WidgetbookComponent(
        name: 'AddHoursDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'default',
            builder: (_) => _frame(const AddHoursDialog()),
          ),
        ],
      ),
      WidgetbookComponent(
        name: 'Client week',
        useCases: [
          WidgetbookUseCase(name: 'empty', builder: _clientEmpty),
          WidgetbookUseCase(name: 'open hour', builder: _clientOpen),
          WidgetbookUseCase(name: 'requested', builder: _clientRequested),
        ],
      ),
      WidgetbookComponent(
        name: 'CancelSessionDialog',
        useCases: [
          WidgetbookUseCase(
            name: 'request',
            builder: (_) => _cancel(SessionStatus.requested),
          ),
          WidgetbookUseCase(
            name: 'in time',
            builder: (_) => _cancel(SessionStatus.confirmed),
          ),
          WidgetbookUseCase(
            name: 'late, it counts',
            builder: (_) => _cancel(SessionStatus.confirmed, late: true),
          ),
        ],
      ),
    ],
  );
}

Widget _frame(Widget child) {
  return Theme(
    data: AppTheme.dark(),
    child: Scaffold(
      body: Padding(padding: const EdgeInsets.all(24), child: child),
    ),
  );
}

Widget _empty(BuildContext context) {
  return _frame(AvailabilityWeek(hours: const [], onAdd: () {}));
}

Widget _open(BuildContext context) {
  return _frame(
    const AvailabilityWeek(
      hours: [
        HourSlot(time: '07:00', open: true),
        HourSlot(time: '08:00', open: true),
      ],
    ),
  );
}

Widget _closed(BuildContext context) {
  return _frame(
    const AvailabilityWeek(
      hours: [
        HourSlot(time: '07:00', open: false),
        HourSlot(time: '08:00', open: true),
      ],
    ),
  );
}

Widget _clientEmpty(BuildContext context) {
  return _frame(const ClientWeek(open: [], bookings: []));
}

Widget _clientOpen(BuildContext context) {
  return _frame(
    const ClientWeek(
      open: [HourSlot(time: '07:00', open: true)],
      bookings: [],
    ),
  );
}

Widget _clientRequested(BuildContext context) {
  return _frame(
    ClientWeek(
      open: const [],
      onCancel: (_) {},
      bookings: const [
        WeekBooking(
          id: '1',
          time: '07:00',
          title: 'Alex',
          status: SessionStatus.requested,
          startsAt: '',
          endsAt: '',
        ),
      ],
    ),
  );
}

Widget _cancel(SessionStatus status, {bool late = false}) {
  return _frame(
    CancelSessionDialog(
      booking: WeekBooking(
        id: '1',
        time: '07:00',
        title: 'Alex',
        status: status,
        startsAt: '2026-12-25T00:00:00Z',
        endsAt: '2026-12-25T01:00:00Z',
      ),
      preview: CancelPreview(late: late, counts: late, cutoffHours: 12),
    ),
  );
}

Widget _booked(BuildContext context) {
  return _frame(
    AvailabilityWeek(
      onAdd: () {},
      onToggle: (_) {},
      hours: const [
        HourSlot(time: '07:00', open: true, startsAt: '2026-12-28T00:00:00Z'),
        HourSlot(time: '09:00', open: false, startsAt: '2026-12-28T02:00:00Z'),
      ],
      sessions: const [
        WeekBooking(
          id: '1',
          time: '08:00',
          title: 'Maya Chen',
          clientName: 'Maya Chen',
          status: SessionStatus.confirmed,
          startsAt: '2026-12-28T01:00:00Z',
          endsAt: '2026-12-28T02:00:00Z',
        ),
      ],
    ),
  );
}
