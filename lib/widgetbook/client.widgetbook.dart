import '../core/network/backend.dart';
import '../features/auth/auth_api.dart';
import '../features/balance/balance.dart';
import '../features/balance/client_balance.dart';
import '../features/exercise/demo_loop.dart';
import '../features/exercise/movement.dart';
import '../features/home/client_home.dart';
import '../features/inbox/inbox.dart';
import '../features/profile/account_pages.dart';
import '../features/profile/goal_page.dart';
import '../features/profile/profile_tab.dart';
import '../features/profile/settings_pages.dart';
import '../features/progress/history_page.dart';
import '../features/progress/progress.dart';
import '../features/progress/progress_pages.dart';
import '../features/schedule/cancel_page.dart';
import '../features/schedule/client/client_week.dart';
import '../features/schedule/client/fixed_week.dart';
import '../features/schedule/client/move_page.dart';
import '../features/schedule/client/request_hour.dart';
import '../features/schedule/client/session_page.dart';
import '../features/schedule/domain/hours.dart';
import '../features/solo/solo_day.dart';
import '../core/widgets/page_frame.dart';
import 'sample_club.dart';

final _friday = sampleBooking('friday', day: 25);
final _hour = OpenHour(
  startsAt: DateTime(2026, 12, 24, 7),
  endsAt: DateTime(2026, 12, 24, 8),
);

/// Every page a client can open.
final List<SamplePage> clientPages = [
  (
    'Home',
    () => tabPage(ClientHome(desk: sampleDesk('client'), onSchedule: () {})),
  ),
  (
    'Home, low balance',
    () => tabPage(
      ClientHome(
        desk: sampleDesk(
          'client',
          club: SampleClub(answers: {'GET /v1/balance': balanceJson(2)}),
        ),
        onSchedule: () {},
      ),
    ),
  ),
  (
    'Home, empty',
    () => tabPage(
      ClientHome(
        desk: sampleDesk(
          'client',
          club: SampleClub(
            answers: {
              'GET /v1/home': {'empty_code': 'no_session_today'},
              'GET /v1/bookings': {'bookings': <Object>[]},
              'GET /v1/balance': balanceJson(0, started: false),
            },
          ),
        ),
        onSchedule: () {},
      ),
    ),
  ),
  ('Week', () => tabPage(ClientWeekPage(desk: sampleDesk('client')))),
  (
    'Week, empty',
    () => tabPage(
      ClientWeekPage(
        desk: sampleDesk(
          'client',
          club: SampleClub(
            answers: {
              'GET /v1/availability': const <String, Object>{},
              'GET /v1/bookings': const <String, Object>{},
            },
          ),
        ),
      ),
    ),
  ),
  (
    'Week, no connection',
    () => tabPage(
      ClientWeekPage(
        desk: sampleDesk(
          'client',
          club: SampleClub(
            answers: {'GET /v1/availability': const AuthException('offline')},
          ),
        ),
      ),
    ),
  ),
  (
    'Request an hour',
    () => RequestHourPage(desk: sampleDesk('client'), hour: _hour),
  ),
  (
    'Pick another hour',
    () => PickHourPage(desk: sampleDesk('client'), day: sampleNow),
  ),
  (
    'Fixed week',
    () =>
        FixedWeekPage(desk: sampleDesk('client'), hours: [_hour], start: _hour),
  ),
  (
    'Session, upcoming',
    () => SessionPage(desk: sampleDesk('client'), booking: _friday),
  ),
  (
    'Session, move requested',
    () => SessionPage(
      desk: sampleDesk('client'),
      booking: sampleBooking('friday', day: 25, more: sampleMove),
    ),
  ),
  (
    'Session, late move requested',
    () => SessionPage(
      desk: sampleDesk('client'),
      booking: sampleBooking('now', day: 23, hour: 18, more: sampleLateMove),
    ),
  ),
  (
    'Session, move declined',
    () => SessionPage(
      desk: sampleDesk('client'),
      booking: _friday,
      notice: 'move_declined',
    ),
  ),
  (
    'Session, cover trainer',
    () => SessionPage(
      desk: sampleDesk('client'),
      booking: sampleBooking(
        'friday',
        day: 25,
        trainer: 'Sam Lee',
        more: sampleCover,
      ),
    ),
  ),
  (
    'Session, requested',
    () => SessionPage(
      desk: sampleDesk('client'),
      booking: sampleBooking('asked', day: 24, status: 'requested'),
    ),
  ),
  ('Move', () => MovePage(desk: sampleDesk('client'), booking: _friday)),
  (
    'Move, asked late',
    () => MovePage(
      desk: sampleDesk('client'),
      booking: sampleBooking('now', day: 23, hour: 18),
    ),
  ),
  (
    'Cancel, does not count',
    () => CancelPage(desk: sampleDesk('client'), booking: _friday),
  ),
  (
    'Cancel while a move waits',
    () => CancelPage(
      desk: sampleDesk('client'),
      booking: sampleBooking('friday', day: 25, more: sampleMove),
    ),
  ),
  (
    'Cancel, counts',
    () => CancelPage(
      desk: sampleDesk(
        'client',
        club: SampleClub(
          answers: {
            'GET /v1/bookings/friday/cancel-preview': {
              'late': true,
              'counts': true,
              'cancel_cutoff_hours': 12,
            },
          },
        ),
      ),
      booking: _friday,
    ),
  ),
  (
    'Balance',
    () => ClientBalancePage(desk: sampleDesk('client'), trainerName: 'Alex'),
  ),
  (
    'Report a mistake',
    () {
      final balance = Balance.fromJson(balanceJson(6));
      return ReportMistakePage(
        desk: sampleDesk('client'),
        balance: balance,
        entry: balance.entries.first,
        trainerName: 'Alex',
      );
    },
  ),
  (
    'Solo day',
    () => SoloDayPage(desk: sampleDesk('client'), trainerName: 'Alex'),
  ),
  (
    'Solo day, none',
    () => SoloDayPage(
      desk: sampleDesk(
        'client',
        club: SampleClub(
          answers: {
            'GET /v1/solo-plans': const AuthException('none', status: 404),
          },
        ),
      ),
      trainerName: 'Alex',
    ),
  ),
  (
    'Movement with a tip',
    () => const PageFrame(
      title: 'Farmer carry',
      children: [
        DemoLoop(
          movement: Movement(
            slug: 'farmer-carry',
            name: 'Farmer carry',
            cueEn: 'Stand tall and walk slowly.',
            cueId: 'Berdiri tegak dan jalan pelan.',
          ),
        ),
      ],
    ),
  ),
  ('History', () => tabPage(HistoryTab(desk: sampleDesk('client')))),
  (
    'History, empty',
    () => tabPage(
      HistoryTab(
        desk: sampleDesk(
          'client',
          club: SampleClub(
            answers: {'GET /v1/history': const <String, Object>{}},
          ),
        ),
      ),
    ),
  ),
  (
    'Session log, read only',
    () => ReadSessionPage(
      desk: sampleDesk('client'),
      booking: sampleBooking('done', day: 21, status: 'completed'),
    ),
  ),
  (
    'Progress of one exercise',
    () => TrendView(exercise: ExerciseProgress.fromJson(sampleTrend)),
  ),
  (
    'Progress, too early',
    () => TrendView(
      exercise: ExerciseProgress.fromJson({
        ...sampleTrend,
        'points': rowsOf(sampleTrend, 'points').take(1).toList(),
      }),
    ),
  ),
  ('Updates', () => InboxPage(desk: sampleDesk('client'))),
  (
    'Updates, empty',
    () => InboxPage(
      desk: sampleDesk(
        'client',
        club: SampleClub(
          answers: {'GET /v1/notifications': const <String, Object>{}},
        ),
      ),
    ),
  ),
  ('Profile', () => tabPage(ProfileTab(desk: sampleDesk('client')))),
  ('Switch center', () => SwitchCenterPage(desk: sampleDesk('client'))),
  (
    'Goal and limits',
    () => GoalPage(desk: sampleDesk('client'), otherName: 'Alex Rivera'),
  ),
  ('Language', () => LanguagePage(desk: sampleDesk('client'))),
  ('Alerts', () => AlertsPage(desk: sampleDesk('client'))),
  ('Allow reminders', () => AllowRemindersPage(desk: sampleDesk('client'))),
  ('Reminders off', () => RemindersOffPage(desk: sampleDesk('client'))),
  ('Privacy', () => PrivacyPage(desk: sampleDesk('client'))),
  ('Delete account', () => DeleteAccountPage(desk: sampleDesk('client'))),
  ('Edit name', () => EditNamePage(desk: sampleDesk('client'))),
  ('Change password', () => ChangePasswordPage(desk: sampleDesk('client'))),
  ('Sign out with unsent logs', () => const UnsentPage()),
];
