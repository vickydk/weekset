import '../../core/widgets/status_chip.dart';
import '../schedule/domain/booking.dart';

/// One alert this phone shows on its own.
class PlannedReminder {
  const PlannedReminder({
    required this.booking,
    required this.at,
    required this.dayBefore,
  });

  final Booking booking;
  final DateTime at;
  final bool dayBefore;

  /// The same alert keeps its number, so planning twice shows it once.
  int get id {
    var hash = dayBefore ? 7 : 11;
    for (final unit in booking.id.codeUnits) {
      hash = (hash * 31 + unit) & 0x3fffffff;
    }
    return hash;
  }
}

/// One day and two hours before each confirmed session of the next 14 days.
/// iOS keeps at most 64 alerts for one app.
List<PlannedReminder> planReminders(List<Booking> bookings, DateTime now) {
  final until = now.add(const Duration(days: 14));
  final out = <PlannedReminder>[
    for (final booking in bookings)
      if (booking.status == SessionStatus.confirmed &&
          booking.startsAt.isBefore(until))
        for (final (before, dayBefore) in const [
          (Duration(days: 1), true),
          (Duration(hours: 2), false),
        ])
          if (booking.startsAt.subtract(before).isAfter(now))
            PlannedReminder(
              booking: booking,
              at: booking.startsAt.subtract(before),
              dayBefore: dayBefore,
            ),
  ]..sort((a, b) => a.at.compareTo(b.at));
  return out.length > 60 ? out.sublist(0, 60) : out;
}

/// What the person chose on an alert.
enum ReminderAnswer { open, coming, move }

/// The phone's own alerts.
abstract class Reminders {
  /// Replaces every planned alert. The words are ready to show.
  Future<void> plan(
    List<PlannedReminder> alerts,
    ReminderWords Function(PlannedReminder) words,
  );
  Future<void> clear();

  /// Asks the phone for permission. False when the phone blocks alerts.
  Future<bool> ask();
  Future<bool> allowed();
  Future<void> openPhoneSettings();
}

class ReminderWords {
  const ReminderWords({
    required this.title,
    required this.body,
    required this.coming,
    required this.move,
  });

  final String title;
  final String body;
  final String coming;
  final String move;
}

/// For tests, the catalogue, and a phone that cannot show alerts.
class NoReminders implements Reminders {
  const NoReminders();

  @override
  Future<bool> allowed() async => false;
  @override
  Future<bool> ask() async => false;
  @override
  Future<void> clear() async {}
  @override
  Future<void> openPhoneSettings() async {}
  @override
  Future<void> plan(
    List<PlannedReminder> alerts,
    ReminderWords Function(PlannedReminder) words,
  ) async {}
}
