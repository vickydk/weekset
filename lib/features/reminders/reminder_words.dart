import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../schedule/domain/booking.dart';
import 'reminders.dart';

/// The words of one alert. A locked phone shows them, so they hold only the
/// hour and the trainer.
ReminderWords reminderWords(AppLocalizations l10n, PlannedReminder alert) {
  final booking = alert.booking;
  final dates = Dates(l10n.localeName);
  return ReminderWords(
    title: l10n.reminderTitle(
      dates.weekday(booking.startsAt),
      booking.time,
      booking.trainerName,
    ),
    body: alert.dayBefore ? l10n.reminderDay : l10n.reminderHours,
    coming: l10n.imComing,
    move: l10n.move,
  );
}

/// Plans the alerts of a client again from what the API says now.
Future<void> planAgain(
  Desk desk,
  AppLocalizations l10n,
  List<Booking> bookings,
) => desk.settings.reminders == true
    ? desk.reminders.plan(
        planReminders(bookings, desk.now()),
        (alert) => reminderWords(l10n, alert),
      )
    : desk.reminders.clear();
