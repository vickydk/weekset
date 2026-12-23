import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekset/features/auth/auth_api.dart';
import 'package:weekset/features/home/home.dart';
import 'package:weekset/features/manager/people.dart';
import 'package:weekset/features/manager/removal.dart';
import 'package:weekset/features/manager/timetable.dart';
import 'package:weekset/features/manager/weekly.dart';
import 'package:weekset/widgetbook/sample_club.dart';

import 'support/phone.dart';

void main() {
  final people = PeopleList.fromJson(samplePeople);

  test('a manager of two branches is one person', () {
    final managers = people.people.where((row) => row.role == 'manager');
    expect(managers.single.branchIds, {'downtown', 'riverside'});
    expect(managers.single.branchName, 'Downtown, Riverside');
  });

  test('the dashboard of a manager keeps nothing about the training', () {
    final home = Home.fromJson({
      'sessions': [
        {
          ...bookingJson('now', day: 23),
          'note': 'secret',
          'exercises': ['bench press'],
        },
      ],
    });
    expect(home.sessions.single.clientName, 'Maya Chen');
  });

  testWidgets('people without a trainer stand out', (tester) async {
    await openPage(tester, tabPage(PeopleTab(desk: sampleDesk('manager'))));
    expect(find.text('No trainer assigned'), findsOneWidget);
    expect(find.text('1 client'), findsOneWidget);
    expect(find.text('Client · Invite not accepted'), findsOneWidget);
  });

  testWidgets('a client gets a trainer', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      PersonPage(
        desk: sampleDesk('manager', club: club),
        personId: 'ruby',
      ),
    );
    await tester.tapText('Assign');
    await tester.tapText('Jon Park');
    await tester.tapText('Assign Jon Park');
    expect(club.bodyOf('POST /v1/assignments'), {
      'client_user_id': 'ruby',
      'trainer_user_id': 'jon',
    });
  });

  testWidgets('a trainer leaves after every client has a decision', (
    tester,
  ) async {
    final club = SampleClub();
    await openPage(
      tester,
      RemoveTrainerPage(
        desk: sampleDesk('manager', club: club),
        person: people.people.firstWhere((row) => row.id == 'jon'),
        page: people,
      ),
    );
    FilledButton remove() =>
        tester.widget(find.widgetWithText(FilledButton, 'Remove trainer'));
    expect(remove().onPressed, isNull);
    await tester.tapText('Eva Stone');
    await tester.tapText('Alex Rivera');
    expect(remove().onPressed, isNull);
    await tester.tapText('Leo Grant');
    await tester.tapText('Cancel the sessions');
    await tester.tapText('Remove trainer');
    expect(club.bodyOf('POST /v1/people/jon/offboard'), {
      'clients': [
        {
          'client_user_id': 'eva',
          'action': 'assign',
          'trainer_user_id': 'alex',
        },
        {'client_user_id': 'leo', 'action': 'cancel', 'trainer_user_id': ''},
      ],
    });
  });

  testWidgets('a count opens its sessions', (tester) async {
    await openPage(tester, WeeklyPage(desk: sampleDesk('manager')));
    expect(find.text('last week 22'), findsOneWidget);
    expect(find.text('No session yet, none booked'), findsOneWidget);
    await tester.tapText('No-show');
    expect(find.text('Jordan Lee'), findsOneWidget);
    expect(find.text('Kai Moreno'), findsOneWidget);
  });

  testWidgets('another free trainer takes one session', (tester) async {
    final club = SampleClub();
    await openPage(
      tester,
      ChangeTrainerPage(
        desk: sampleDesk('manager', club: club),
        booking: sampleBooking('friday', day: 25),
      ),
    );
    await tester.tapText('Sam Lee');
    await tester.tapText('Give to Sam Lee');
    expect(club.bodyOf('POST /v1/bookings/friday/substitute'), {
      'trainer_user_id': 'sam',
    });
  });

  testWidgets('a person with sessions is not removed', (tester) async {
    await openPage(
      tester,
      PausePage(
        desk: sampleDesk(
          'manager',
          club: SampleClub(
            answers: {
              'DELETE /v1/people/ruby': const AuthException(
                'sessions',
                status: 409,
                code: 'has_sessions',
              ),
            },
          ),
        ),
        person: people.people.firstWhere((row) => row.id == 'ruby'),
        removing: true,
      ),
    );
    await tester.tapText('Remove from Harbor Club');
    expect(find.textContaining('still has sessions'), findsOneWidget);
  });
}
