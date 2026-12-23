import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/core/theme/app_theme.dart';
import 'package:weekset/features/schedule/availability_week.dart';
import 'package:weekset/features/schedule/client_week.dart';
import 'package:weekset/core/widgets/status_chip.dart';

void main() {
  testWidgets('the hour is larger than the open or closed label', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: AvailabilityWeek(
            hours: [
              HourSlot(time: '07:00', open: true),
              HourSlot(time: '08:00', open: false),
            ],
          ),
        ),
      ),
    );

    final hour = tester.widget<Text>(find.text('07:00'));
    final open = tester.widget<Text>(find.text('Open'));
    final closed = tester.widget<Text>(find.text('Closed'));
    expect(hour.style!.fontSize!, greaterThan(open.style!.fontSize!));
    expect(closed.data, 'Closed');
  });

  testWidgets('an empty template offers add hours', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AvailabilityWeek(hours: const [], onAdd: () {}),
        ),
      ),
    );
    expect(find.text('No hours yet'), findsOneWidget);
    expect(find.text('Add hours'), findsOneWidget);
  });

  testWidgets('a client week shows an open hour and a requested session', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: ClientWeek(
            open: [HourSlot(time: '07:00', open: true)],
            bookings: [
              WeekBooking(
                id: '1',
                time: '08:00',
                title: 'Alex',
                status: SessionStatus.requested,
                startsAt: '',
                endsAt: '',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Requested'), findsOneWidget);
    final hour = tester.widget<Text>(find.text('07:00'));
    expect(hour.style!.fontSize, 28);
  });

  testWidgets('a booked session sits between the open hours of its day', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    WeekBooking session(String name, SessionStatus status, int hour) {
      final starts = '2026-12-28T0$hour:00:00Z';
      return WeekBooking(
        id: name,
        time: name,
        title: '$name · Rio',
        clientName: name,
        status: status,
        startsAt: starts,
        endsAt: starts,
      );
    }

    final closed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: AvailabilityWeek(
            onToggle: (hour) => closed.add(hour.time),
            hours: const [
              HourSlot(
                time: 'first',
                open: true,
                startsAt: '2026-12-28T04:00:00Z',
              ),
              HourSlot(
                time: 'last',
                open: true,
                startsAt: '2026-12-28T06:00:00Z',
              ),
            ],
            sessions: [
              session('Maya', SessionStatus.confirmed, 5),
              session('Sam', SessionStatus.cancelled, 7),
              session('Nia', SessionStatus.declined, 7),
            ],
          ),
        ),
      ),
    );
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final maya = top(find.text('Maya').first);
    expect(maya, greaterThan(top(find.text('first'))));
    expect(maya, lessThan(top(find.text('last'))));
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.text('Sam'), findsNothing);
    expect(find.text('Nia'), findsNothing);
    expect(find.textContaining(' Dec'), findsOneWidget);
    await tester.tap(find.text('Close').first);
    expect(closed, ['first']);
  });
}
