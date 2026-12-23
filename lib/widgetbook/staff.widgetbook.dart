import '../features/manager/branches.dart';
import '../features/manager/people.dart';
import '../features/manager/removal.dart';
import '../features/manager/timetable.dart';
import '../features/manager/today.dart';
import '../features/manager/weekly.dart';
import '../core/widgets/status_chip.dart';
import 'sample_club.dart';

final _people = PeopleList.fromJson(samplePeople);
Person _person(String id) => _people.people.firstWhere((row) => row.id == id);

/// Every page a manager or a center account can open.
final List<SamplePage> staffPages = [
  (
    'Manager, today',
    () => tabPage(
      StaffToday(
        desk: sampleDesk(
          'manager',
          club: SampleClub(answers: {'GET /v1/home': sampleBranchHome}),
        ),
        onPeople: () {},
      ),
    ),
  ),
  (
    'Manager, today empty',
    () => tabPage(
      StaffToday(
        desk: sampleDesk(
          'manager',
          club: SampleClub(
            answers: {
              'GET /v1/home': {'empty_code': 'branch_empty'},
            },
          ),
        ),
        onPeople: () {},
      ),
    ),
  ),
  ('This week', () => WeeklyPage(desk: sampleDesk('manager'))),
  (
    'This week, empty',
    () => WeeklyPage(
      desk: sampleDesk(
        'manager',
        club: SampleClub(
          answers: {'GET /v1/reports/weekly': const <String, Object>{}},
        ),
      ),
    ),
  ),
  (
    'Sessions of the week',
    () => WeekSessionsPage(
      place: 'Harbor Club',
      range: 'Mon 21 to Sun 27 Dec',
      status: SessionStatus.noShow,
      sessions: [
        sampleBooking('m1', day: 21, status: 'no_show'),
        sampleBooking('m2', day: 22, status: 'no_show'),
      ],
    ),
  ),
  ('Schedule', () => tabPage(TimetableTab(desk: sampleDesk('manager')))),
  (
    'Change trainer',
    () => ChangeTrainerPage(
      desk: sampleDesk('manager'),
      booking: sampleBooking('friday', day: 25),
    ),
  ),
  ('People', () => tabPage(PeopleTab(desk: sampleDesk('manager')))),
  ('Person', () => PersonPage(desk: sampleDesk('manager'), personId: 'ruby')),
  (
    'Assign trainer',
    () => AssignTrainerPage(
      desk: sampleDesk('manager'),
      person: _person('ruby'),
      trainers: _people.trainersAt('downtown'),
    ),
  ),
  (
    'Suspend',
    () => PausePage(desk: sampleDesk('manager'), person: _person('ruby')),
  ),
  (
    'Remove trainer',
    () => RemoveTrainerPage(
      desk: sampleDesk('manager'),
      person: _person('jon'),
      page: _people,
    ),
  ),
  ('Invite', () => InvitePersonPage(desk: sampleDesk('manager'))),
  ('Code ready', () => const CodeReadyPage(code: '1f2e3d4c5b6a7980')),
  (
    'Branch',
    () => tabPage(BranchTab(desk: sampleDesk('manager'), branchId: 'downtown')),
  ),
  (
    'Center, today',
    () => tabPage(
      StaffToday(
        desk: sampleDesk(
          'center_admin',
          club: SampleClub(answers: {'GET /v1/home': sampleCenterHome}),
        ),
        onPeople: () {},
      ),
    ),
  ),
  ('Center, this week', () => WeeklyPage(desk: sampleDesk('center_admin'))),
  (
    'Center, branches',
    () => tabPage(BranchesTab(desk: sampleDesk('center_admin'))),
  ),
  (
    'Center, new branch',
    () => EditBranchPage(desk: sampleDesk('center_admin')),
  ),
  (
    'Center, people',
    () => tabPage(PeopleTab(desk: sampleDesk('center_admin'))),
  ),
  (
    'Center, invite a manager',
    () => InvitePersonPage(desk: sampleDesk('center_admin'), role: 'manager'),
  ),
  (
    'Center, branches of a manager',
    () => ManagerBranchesPage(
      desk: sampleDesk('center_admin'),
      person: _person('lee'),
    ),
  ),
  ('Center', () => tabPage(CenterTab(desk: sampleDesk('center_admin')))),
  ('Edit center', () => EditCenterPage(desk: sampleDesk('center_admin'))),
];
