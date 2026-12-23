import '../features/auth/auth_api.dart';
import '../features/balance/balance.dart';
import '../features/balance/trainer_balance.dart';
import '../features/clients/add_client.dart';
import '../features/clients/client_page.dart';
import '../features/clients/clients_tab.dart';
import '../features/exercise/movement.dart';
import '../features/home/home.dart';
import '../features/home/trainer_today.dart';
import '../features/inbox/inbox.dart';
import '../features/profile/account_pages.dart';
import '../features/profile/goal_page.dart';
import '../features/profile/profile_tab.dart';
import '../features/profile/settings_pages.dart';
import '../features/progress/progress_pages.dart';
import '../features/schedule/cancel_page.dart';
import '../features/schedule/domain/hours.dart';
import '../features/schedule/domain/log.dart';
import '../features/schedule/trainer/hours_tab.dart';
import '../features/schedule/trainer/requests.dart';
import '../features/schedule/trainer/trainer_session.dart';
import '../features/schedule/trainer/trainer_week.dart';
import '../features/session_log/presentation/edit_exercise.dart';
import '../features/session_log/presentation/session_log_page.dart';
import '../features/solo/assign_solo.dart';
import '../features/solo/solo.dart';
import '../features/solo/solo_result.dart';
import 'sample_club.dart';

final _now = sampleBooking('now', day: 23);
final _friday = sampleBooking('friday', day: 25);
final _week = HomeRequest(
  id: 'week',
  seriesId: 'week',
  clientName: 'Maya Chen',
  kind: 'series',
  dates: [for (var i = 0; i < 24; i++) DateTime(2027, 1, 4 + i * 2, 7)],
);
final _squat = LogExercise.fromJson(
  (sampleLog['exercises']! as List).first as Map<String, dynamic>,
);

/// Every page a trainer can open.
final List<SamplePage> trainerPages = [
  (
    'Today',
    () => tabPage(TrainerToday(desk: sampleDesk('trainer'), onHours: () {})),
  ),
  (
    'Today, a request',
    () => tabPage(
      TrainerTodayView(
        desk: sampleDesk('trainer'),
        home: Home(requests: [_week]),
        onHours: () {},
        onRequest: (_) {},
        onSession: (_) {},
        onWeek: () {},
        onUpdates: () {},
        unread: 2,
      ),
    ),
  ),
  (
    'Today, empty',
    () => tabPage(
      TrainerToday(
        desk: sampleDesk(
          'trainer',
          club: SampleClub(
            answers: {
              'GET /v1/home': {'empty_code': 'no_one_booked'},
            },
          ),
        ),
        onHours: () {},
      ),
    ),
  ),
  (
    'Fixed week request',
    () => FixedWeekRequestPage(desk: sampleDesk('trainer'), request: _week),
  ),
  ('Booked sessions', () => TrainerWeekPage(desk: sampleDesk('trainer'))),
  (
    'Request',
    () => TrainerSessionPage(
      desk: sampleDesk('trainer'),
      booking: sampleBooking('asked', day: 24, status: 'requested'),
    ),
  ),
  (
    'Move request',
    () => TrainerSessionPage(
      desk: sampleDesk('trainer'),
      booking: sampleBooking('friday', day: 25, more: sampleMove),
    ),
  ),
  (
    'Move request, asked late',
    () => TrainerSessionPage(
      desk: sampleDesk('trainer'),
      booking: sampleBooking('now', day: 23, hour: 18, more: sampleLateMove),
    ),
  ),
  (
    'Session, upcoming',
    () => TrainerSessionPage(desk: sampleDesk('trainer'), booking: _friday),
  ),
  (
    'Session, outcome',
    () => TrainerSessionPage(desk: sampleDesk('trainer'), booking: _now),
  ),
  (
    'Session, no-show',
    () => TrainerSessionPage(
      desk: sampleDesk('trainer'),
      booking: sampleBooking(
        'now',
        day: 23,
        status: 'no_show',
        more: {'counts_session': true},
      ),
    ),
  ),
  (
    'Cover session',
    () => CoverSessionPage(
      desk: sampleDesk('trainer'),
      booking: sampleBooking('friday', day: 25, more: sampleCover),
      onLog: () {},
    ),
  ),
  (
    'Cover session, nothing shared',
    () => CoverSessionPage(
      desk: sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {
            'GET /v1/bookings/friday/training-profile': {'shared': false},
          },
        ),
      ),
      booking: sampleBooking('friday', day: 25, more: sampleCover),
      onLog: () {},
    ),
  ),
  (
    'Cancel session',
    () => CancelPage(desk: sampleDesk('trainer'), booking: _friday),
  ),
  (
    'Session log',
    () => SessionLogPage(desk: sampleDesk('trainer'), booking: _now),
  ),
  (
    'Session log, empty',
    () => SessionLogPage(
      desk: sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {
            'GET /v1/bookings/now/log-draft': {'source': 'empty'},
          },
        ),
      ),
      booking: _now,
    ),
  ),
  (
    'Edit exercise',
    () => EditExercisePage(
      clientName: 'Maya Chen',
      exercise: _squat,
      last: 'Last time: 50 kg, 6 reps.',
      canMoveUp: true,
    ),
  ),
  (
    'Edit one set',
    () => EditSetPage(
      eyebrow: 'Back squat',
      number: 1,
      set: _squat.sets.first,
      canRemove: true,
    ),
  ),
  (
    'Add exercise',
    () => PickExercisePage(
      desk: sampleDesk('trainer'),
      known: const ['Back squat'],
    ),
  ),
  (
    'Log changed elsewhere',
    () => LogChangedPage(
      booking: _now,
      here: DateTime(2026, 12, 23, 8, 5),
      online: DateTime(2026, 12, 23, 8, 2),
    ),
  ),
  ('Hours', () => tabPage(HoursTab(desk: sampleDesk('trainer')))),
  (
    'Set hours',
    () => SetHoursPage(
      desk: sampleDesk('trainer'),
      template: splitHours(1, '07:00', '09:00'),
    ),
  ),
  (
    'Hours of one day',
    () => DayHoursPage(weekday: 1, hours: splitHours(1, '07:00', '09:00')),
  ),
  ('Clients', () => tabPage(ClientsTab(desk: sampleDesk('trainer')))),
  (
    'Clients at a center, empty',
    () => tabPage(
      ClientsTab(
        desk: sampleDesk(
          'trainer',
          club: SampleClub(
            answers: {
              'GET /v1/clients': const <String, Object>{},
              'GET /v1/client-invites': const AuthException('no', status: 404),
            },
          ),
        ),
      ),
    ),
  ),
  ('Add client', () => AddClientPage(desk: sampleDesk('trainer'))),
  (
    'Invite QR code',
    () => const InviteQrPage(
      invite: NewInvite(
        clientName: 'Nina Hart',
        token: '0123456789abcdef0123456789abcdef',
        link: 'https://links.example/join?token=sample',
      ),
    ),
  ),
  ('Waiting to join', () => InvitesPage(desk: sampleDesk('trainer'))),
  (
    'Client',
    () => ClientPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      name: 'Maya Chen',
    ),
  ),
  (
    'Client balance',
    () => TrainerBalancePage(desk: sampleDesk('trainer'), clientId: 'maya'),
  ),
  (
    'Client balance, not started',
    () => TrainerBalancePage(
      desk: sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {
            'GET /v1/clients/maya/balance': balanceJson(0, started: false),
          },
        ),
      ),
      clientId: 'maya',
    ),
  ),
  (
    'Add sessions',
    () => AddSessionsPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      clientName: 'Maya Chen',
      balance: Balance.fromJson(balanceJson(6)),
    ),
  ),
  (
    'Correct the balance',
    () => CorrectBalancePage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      clientName: 'Maya Chen',
      balance: Balance.fromJson(balanceJson(6)),
    ),
  ),
  (
    'Low balance',
    () => LowBalancePage(
      desk: sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {'GET /v1/clients/maya/balance': balanceJson(2)},
        ),
      ),
      clientId: 'maya',
    ),
  ),
  (
    'Mistake note',
    () => MistakeNotePage(desk: sampleDesk('trainer'), clientId: 'maya'),
  ),
  (
    'Client goal and limits',
    () => GoalPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      otherName: 'Maya Chen',
    ),
  ),
  (
    'Client progress',
    () => ClientProgressPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      clientName: 'Maya Chen',
    ),
  ),
  (
    'Assign a solo day',
    () => AssignSoloPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      clientName: 'Maya Chen',
    ),
  ),
  (
    'Solo day already logged',
    () => LoggedPlanPage(
      desk: sampleDesk('trainer'),
      clientId: 'maya',
      clientName: 'Maya Chen',
      date: sampleNow,
    ),
  ),
  ('Library', () => LibraryPage(desk: sampleDesk('trainer'))),
  (
    'Movement',
    () => const MovementPage(
      movement: Movement(slug: 'squat', name: 'Squat'),
    ),
  ),
  (
    'Solo exercise',
    () => const SoloItemPage(
      item: SoloItem(slug: 'plank', name: 'Plank', reps: 40),
      isNew: true,
    ),
  ),
  (
    'Solo result',
    () => SoloResultPage(
      desk: sampleDesk(
        'trainer',
        club: SampleClub(
          answers: {'GET /v1/solo-plans': soloJson(logged: true)},
        ),
      ),
      clientId: 'maya',
      date: sampleNow,
    ),
  ),
  ('Updates', () => InboxPage(desk: sampleDesk('trainer'))),
  ('Profile', () => tabPage(ProfileTab(desk: sampleDesk('trainer')))),
  ('Session rules', () => SessionRulesPage(desk: sampleDesk('trainer'))),
  ('Alerts', () => AlertsPage(desk: sampleDesk('trainer'))),
  ('Privacy', () => PrivacyPage(desk: sampleDesk('trainer'))),
];
