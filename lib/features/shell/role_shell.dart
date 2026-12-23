import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/desk.dart';
import '../../core/l10n/l10n.dart';
import '../../core/routing/app_router.dart';
import '../../core/storage/app_settings.dart';
import '../../core/widgets/app_tab_bar.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/status_chip.dart';
import '../auth/auth_api.dart';
import '../auth/session_backend.dart';
import '../auth/session_controller.dart';
import '../clients/clients_tab.dart';
import '../home/client_home.dart';
import '../home/trainer_today.dart';
import '../inbox/inbox.dart';
import '../manager/branches.dart';
import '../manager/people.dart';
import '../manager/timetable.dart';
import '../manager/today.dart';
import '../profile/profile_tab.dart';
import '../profile/settings_pages.dart';
import '../progress/history_page.dart';
import '../reminders/phone_reminders.dart';
import '../reminders/push.dart';
import '../reminders/reminder_words.dart';
import '../reminders/reminders.dart';
import '../schedule/client/client_week.dart';
import '../schedule/client/session_page.dart';
import '../schedule/domain/booking.dart';
import '../schedule/trainer/hours_tab.dart';
import '../schedule/trainer/trainer_session.dart';
import '../session_log/drafts.dart';
import '../solo/solo.dart';

/// Builds the [Desk] of the open membership from the session, and keeps the
/// phone's own work going: unsent logs, reminders and push.
class RoleShell extends StatefulWidget {
  const RoleShell({
    required this.session,
    required this.settings,
    this.reminders = const NoReminders(),
    this.push = const NoPush(),
    this.now,
    super.key,
  });

  final SessionController session;
  final AppSettings settings;
  final Reminders reminders;
  final Push push;
  final DateTime Function()? now;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> with WidgetsBindingObserver {
  final _changes = Changes();
  final _subscriptions = <StreamSubscription<Object?>>[];
  late Desk _desk = _makeDesk();
  Timer? _soon;
  bool _asked = false;

  /// The client asked nothing yet, so the shell may ask about reminders.
  bool get _isClient => _desk.membership.role == 'client';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.session
      ..addListener(_sessionChanged)
      ..onSignOut = _leave
      ..onForgotten = widget.reminders.clear;
    _changes.addListener(_planSoon);
    final reminders = widget.reminders;
    if (reminders is PhoneReminders) {
      _subscriptions.add(
        reminders.answers.listen((row) => _openBooking(row.$1, row.$2)),
      );
    }
    _subscriptions
      ..add(widget.push.arrived.listen((_) => _changes.ring()))
      ..add(widget.push.opened.listen(_openPush))
      ..add(widget.push.renewed.listen((_) => _register()));
    WidgetsBinding.instance.addPostFrameCallback((_) => _started());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.session
      ..removeListener(_sessionChanged)
      ..onSignOut = null
      ..onForgotten = null;
    for (final row in _subscriptions) {
      row.cancel();
    }
    _soon?.cancel();
    _changes.dispose();
    super.dispose();
  }

  Future<void> _started() async {
    final reminders = widget.reminders;
    final first = reminders is PhoneReminders ? reminders.takeFirst() : null;
    final push = await widget.push.takeFirst();
    if (!mounted) return;
    if (first != null) {
      unawaited(_openBooking(first.$1, first.$2));
    } else if (push != null) {
      _openPush(push);
    }
    unawaited(_register());
    await _catchUp();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_catchUp());
      _changes.ring();
    }
  }

  /// Sends what waited for a signal, then plans the reminders again.
  Future<void> _catchUp() async {
    final desk = _desk;
    final id = desk.person.id;
    if (_isClient) {
      await SoloDraft.sendWaiting(desk.api, desk.store, id);
    } else if (desk.membership.role == 'trainer') {
      final sent = await LogDrafts(desk.store, id).sendWaiting(desk.api);
      if (sent > 0 && mounted) {
        say(context, context.l10n.logsSent(sent));
        _changes.ring();
      }
    }
    await _plan();
  }

  void _planSoon() {
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 1), _plan);
  }

  Future<void> _plan() async {
    if (!mounted || !_isClient) return;
    final desk = _desk;
    final l10n = context.l10n;
    final List<Booking> bookings;
    try {
      final now = desk.now();
      bookings = await loadBookings(
        desk.api,
        now,
        now.add(const Duration(days: daysAhead)),
      );
      // The person left or changed the center meanwhile.
      if (!mounted || desk != _desk) return;
      await planAgain(desk, l10n, bookings);
    } on Object {
      // The alerts that are planned already stay.
      return;
    }
    final confirmed = bookings.any(
      (row) => row.status == SessionStatus.confirmed,
    );
    if (!mounted || _asked || !confirmed || desk.settings.reminders != null) {
      return;
    }
    // Only from a tab. A page the person works on is not covered.
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _asked = true;
    await open<void>(context, AllowRemindersPage(desk: desk));
    await _register();
  }

  Future<void> _register() async {
    final role = _desk.membership.role;
    if (role != 'client' && role != 'trainer') return;
    try {
      // The phone's question comes with the reminders, not at the start.
      if (!await widget.reminders.allowed()) return;
      await registerDevice(
        _desk.api,
        _desk.store,
        widget.push,
        widget.settings.spoken,
      );
    } on Object {
      // The inbox still has every notice.
    }
  }

  Future<void> _leave() async {
    await widget.reminders.clear();
    await removeDevice(_desk.api, _desk.store);
  }

  Future<void> _openBooking(String id, ReminderAnswer answer) async {
    if (!mounted) return;
    final desk = _desk;
    await open<void>(
      context,
      SessionById(
        desk: desk,
        id: id,
        builder: (booking) => desk.membership.role == 'trainer'
            ? TrainerSessionPage(desk: desk, booking: booking)
            : SessionPage(desk: desk, booking: booking, answer: answer),
      ),
    );
  }

  void _openPush(PushNotice notice) {
    if (!mounted) return;
    if (notice.centerId.isNotEmpty &&
        notice.centerId != _desk.membership.fitnessCenterId) {
      widget.session.selectCenter(notice.centerId);
    }
    _changes.ring();
    if (notice.bookingId.isEmpty) {
      unawaited(open<void>(context, InboxPage(desk: _desk)));
    } else {
      unawaited(_openBooking(notice.bookingId, ReminderAnswer.open));
    }
  }

  void _sessionChanged() {
    if (!mounted || widget.session.gate != Gate.shell) return;
    final before = _desk.membership.fitnessCenterId;
    setState(() => _desk = _makeDesk());
    if (before != _desk.membership.fitnessCenterId) _planSoon();
  }

  String? get _branchId {
    final branches = _membership.branches;
    final picked = widget.session.selectedBranchId;
    if (picked != null && branches.any((row) => row.id == picked)) {
      return picked;
    }
    return branches.isEmpty ? null : branches.first.id;
  }

  Membership get _membership {
    final profile = widget.session.profile!;
    final center = widget.session.centerHeader;
    return profile.memberships.firstWhere(
      (row) => row.fitnessCenterId == center && row.status == 'active',
      orElse: () => profile.activeMembership!,
    );
  }

  Desk _makeDesk() {
    final session = widget.session;
    var membership = _membership;
    final branch = membership.role == 'manager' ? _branchId : null;
    if (branch != null) {
      membership = membership.atBranch(branch);
    }
    return Desk(
      api: SessionBackend(
        session,
        centerId: membership.fitnessCenterId,
        branchId: branch,
      ),
      store: session.store,
      settings: widget.settings,
      person: session.profile!,
      membership: membership,
      reminders: widget.reminders,
      changes: _changes,
      now: widget.now,
      account: AccountActions(
        signOut: session.signOut,
        reload: session.reload,
        // Google and Apple keep their own passwords.
        changePassword: (session.signIn.current?.hasPassword ?? false)
            ? session.changePassword
            : null,
        selectCenter: session.selectCenter,
        selectBranch: session.selectBranch,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RoleTabs(
    // Another center or branch starts clean.
    key: ValueKey((_desk.membership.fitnessCenterId, _branchId)),
    desk: _desk,
    branchId: _branchId,
  );
}

/// The four tabs of one role.
class RoleTabs extends StatefulWidget {
  const RoleTabs({
    required this.desk,
    this.branchId,
    this.initialPath,
    super.key,
  });

  final Desk desk;
  final String? branchId;
  final String? initialPath;

  @override
  State<RoleTabs> createState() => _RoleTabsState();
}

class _RoleTabsState extends State<RoleTabs> {
  late String _path = AppRouter.coerce(
    widget.desk.membership.role,
    widget.initialPath ?? '',
  );

  void _go(String path) => setState(() => _path = path);

  @override
  Widget build(BuildContext context) {
    final tabs = roleTabs(context.l10n, widget.desk.membership.role);
    final index = tabs.indexWhere((tab) => tab.$2 == _path);
    return Scaffold(
      body: SafeArea(bottom: false, child: _body(tabs[index].$2)),
      bottomNavigationBar: AppTabBar(
        items: [for (final tab in tabs) tab.$1],
        selectedIndex: index,
        onSelected: (next) => _go(tabs[next].$2),
      ),
    );
  }

  Widget _body(String path) {
    final desk = widget.desk;
    return switch (path) {
      AppRouter.clientHome => ClientHome(
        desk: desk,
        onSchedule: () => _go(AppRouter.clientSchedule),
      ),
      AppRouter.clientSchedule => ClientWeekPage(desk: desk),
      AppRouter.clientHistory => HistoryTab(desk: desk),
      AppRouter.clientProfile ||
      AppRouter.trainerProfile => ProfileTab(desk: desk),
      AppRouter.trainerToday => TrainerToday(
        desk: desk,
        onHours: () => _go(AppRouter.trainerAvailability),
      ),
      AppRouter.trainerAvailability => HoursTab(desk: desk),
      AppRouter.trainerClients => ClientsTab(desk: desk),
      AppRouter.managerToday => StaffToday(
        desk: desk,
        onPeople: () => _go(AppRouter.managerPeople),
      ),
      AppRouter.centerToday => StaffToday(
        desk: desk,
        onPeople: () => _go(AppRouter.centerPeople),
      ),
      AppRouter.managerPeople ||
      AppRouter.centerPeople => PeopleTab(desk: desk),
      AppRouter.managerSchedule => TimetableTab(desk: desk),
      AppRouter.managerBranch => BranchTab(
        desk: desk,
        branchId: widget.branchId,
      ),
      AppRouter.centerBranches => BranchesTab(desk: desk),
      _ => CenterTab(desk: desk),
    };
  }
}

/// The names and paths of a role's tabs. Staff of a center read English.
List<(String, String)> roleTabs(AppLocalizations l10n, String role) =>
    switch (role) {
      'trainer' => [
        (l10n.tabToday, AppRouter.trainerToday),
        (l10n.tabHours, AppRouter.trainerAvailability),
        (l10n.tabClients, AppRouter.trainerClients),
        (l10n.profile, AppRouter.trainerProfile),
      ],
      'manager' => const [
        ('Today', AppRouter.managerToday),
        ('People', AppRouter.managerPeople),
        ('Schedule', AppRouter.managerSchedule),
        ('Branch', AppRouter.managerBranch),
      ],
      'center_admin' => const [
        ('Today', AppRouter.centerToday),
        ('Branches', AppRouter.centerBranches),
        ('People', AppRouter.centerPeople),
        ('Center', AppRouter.centerProfile),
      ],
      _ => [
        (l10n.tabHome, AppRouter.clientHome),
        (l10n.tabSchedule, AppRouter.clientSchedule),
        (l10n.history, AppRouter.clientHistory),
        (l10n.profile, AppRouter.clientProfile),
      ],
    };
