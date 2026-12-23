import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:weekset/core/firebase/firebase_settings.dart';

import 'club.dart';
import 'hand.dart';

// Runs the real app against a real, local API and the Firebase emulator:
//   flutter test integration_test -d <device> \
//     --dart-define=API_URL=http://localhost:8080 \
//     --dart-define=FIREBASE_AUTH_EMULATOR=localhost:9099

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(FirebaseSettings.start);

  testWidgets('a session is asked for, confirmed, logged and read', (
    tester,
  ) async {
    final club = Club.open();
    await club.openCenter();
    final downtown = await club.branchId('Downtown');
    await club.join('Alex', 'trainer', downtown);
    await club.join('Maya', 'client', downtown);
    await club.assign('Maya', 'Alex');
    final soon = minuteIn(const Duration(seconds: 75));
    await club.openHours('Alex', [soon]);

    await tester.signIn(club, 'Maya');
    await tester.choose('Schedule');
    await tester.choose('Tap to request');
    await tester.choose('Request this hour');
    await tester.see('Back to this week');

    await tester.signIn(club, 'Alex');
    await tester.see('Waiting for your answer');
    await tester.choose('Maya');
    await tester.choose('Confirm');
    await tester.see('1 session today');

    // The log opens when the session starts.
    final wait = soon.difference(DateTime.now()) + const Duration(seconds: 2);
    if (!wait.isNegative) {
      await tester.runAsync(() => Future<void>.delayed(wait));
    }
    await tester.choose('Hours');
    await tester.choose('Today');
    await tester.choose('Maya');
    await tester.see('Did Maya train?');
    await tester.choose('Open session log');
    await tester.choose('Add first exercise');
    await tester.choose('Squat', part: true, first: true);
    await tester.choose('Add to log');
    await tester.write('Hinge slower on the way down', 'felt stronger');
    await tester.choose('Finish session');
    await tester.see('Completed');

    await tester.signIn(club, 'Maya');
    await tester.choose('History');
    await tester.choose('Alex', part: true);
    await tester.see('felt stronger');
    expect(find.byType(TextField), findsNothing);

    await club.register('Morgan', 'manager');
    final invite = await club.call(
      'POST',
      '/v1/invites',
      who: 'Ada',
      body: {
        'email': club.email('Morgan'),
        'role': 'manager',
        'branch_ids': [downtown],
      },
    );
    await club.accept('Morgan', invite['code'] as String);
    await tester.signIn(club, 'Morgan');
    await tester.see('Who trains today');
    await tester.choose('Schedule');
    await tester.see('Maya');
    expect(find.textContaining('felt stronger'), findsNothing);
    await tester.choose('Today');
    await tester.choose('See this week');
    await tester.choose('Completed');
    await tester.see('with Alex', part: true);
    expect(find.textContaining('felt stronger'), findsNothing);

    await tester.signIn(club, 'Ada');
    await tester.see('How each branch is doing.');
    await tester.see('1 session');
    await tester.see('Alex · Maya');
  });

  testWidgets('a center and its manager run a branch', (tester) async {
    final club = Club.open();
    await club.openCenter();
    await club.register('Morgan', 'manager');
    final downtown = await club.branchId('Downtown');

    // The center account.
    await tester.signIn(club, 'Ada');
    await tester.see('Invite a manager for Downtown.');
    await tester.choose('Branches');
    await tester.see('No manager on this branch');
    await tester.choose('Add branch');
    await tester.write('Riverside', 'Uptown');
    await tester.choose('Save branch');
    await tester.see('Uptown');
    await tester.choose('Uptown');
    await tester.write('Riverside', 'Hilltop');
    await tester.choose('Save name');
    await tester.see('Hilltop');

    await tester.choose('People');
    await tester.choose('Invite');
    await tester.choose('Manager');
    await tester.write('jon@harbor.club', club.email('Nobody'));
    await tester.choose('Create code');
    await tester.see('register first', part: true);
    await tester.write('jon@harbor.club', club.email('Morgan'));
    await tester.choose('Create code');
    await tester.see('Code ready');
    final code = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    await club.accept('Morgan', code);
    await tester.choose('Done');
    await tester.see(club.email('Morgan'));

    await tester.choose('Center');
    await tester.choose('Edit center');
    await tester.write('Harbor Club', 'Harbor Gym');
    await tester.choose('Save');
    await tester.see('Harbor Gym');

    // Other people join meanwhile.
    for (final (who, role) in [
      ('Alex', 'trainer'),
      ('Sam', 'trainer'),
      ('Maya', 'client'),
      ('Jordan', 'client'),
    ]) {
      await club.join(who, role, downtown);
    }
    await club.assign('Jordan', 'Alex');
    final tomorrow = minuteIn(const Duration(hours: 24, minutes: 10));
    await club.openHours('Alex', [tomorrow]);
    await club.openHours('Sam', [tomorrow]);
    await club.book('Jordan', 'Alex', tomorrow);

    await tester.choose('Today');
    await tester.signIn(club, 'Ada');
    await tester.see('Invite a manager for Hilltop.');
    await tester.see('1 has no trainer', part: true);
    await tester.choose('People');
    await tester.choose('Morgan');
    await tester.choose('Branches');
    await tester.choose('Hilltop');
    await tester.choose('Save branches');
    await tester.see('Hilltop', part: true);

    // The manager.
    await tester.signIn(club, 'Morgan');
    await tester.see('What is stuck at this branch.');
    await tester.choose('Assign');
    await tester.choose('Maya');
    await tester.choose('Assign');
    await tester.choose('Sam');
    await tester.choose('Assign Sam');
    await tester.see('Change trainer');
    await tester.choose('Suspend');
    await tester.choose('Pause membership');
    await tester.choose('Restore');
    await tester.see('Suspend');
    await tester.back();

    await tester.choose('Schedule');
    await tester.choose('${tomorrow.day}');
    await tester.choose('Jordan');
    await tester.choose('Sam');
    await tester.choose('Give to Sam');
    await tester.see('Jordan, for Alex');

    await tester.choose('People');
    // The name also stands under each client of Alex.
    await tester.choose('Alex', first: true);
    await tester.choose('Remove');
    await tester.see('Before Alex leaves');
    await tester.choose('Jordan');
    await tester.choose('Sam');
    await tester.see('Every client has a decision.');
    await tester.choose('Remove trainer');
    await tester.see('Trainers and clients at this branch.');
    await tester.gone('Alex');
    await tester.see('2 clients');

    await tester.choose('Today');
    await tester.choose('See this week');
    await tester.see('No sessions ended this week.');
    await tester.back();
    await tester.choose('Branch');
    await tester.choose('Hilltop');
    await tester.choose('People');
    await tester.gone('Maya');
  });
}
