import 'package:flutter/material.dart';

import '../../../core/desk.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/network/backend.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/page_frame.dart';
import '../../../core/widgets/primary_button.dart';
import '../booking_row.dart';
import '../client/client_week.dart';
import '../domain/booking.dart';
import '../domain/hours.dart';
import 'trainer_session.dart';

/// The trainer's Hours tab: which hours clients can ask for.
class HoursTab extends StatelessWidget {
  const HoursTab({required this.desk, super.key});

  final Desk desk;

  Future<(HoursPage, List<Booking>)> _load() async {
    final now = desk.now();
    final until = now.add(const Duration(days: daysAhead));
    return (
      loadHours(desk.api, now, until),
      loadBookings(desk.api, now, until),
    ).wait;
  }

  @override
  Widget build(BuildContext context) => Loader(
    tab: true,
    load: _load,
    listen: desk.changes,
    builder: (context, data, reload) => HoursView(
      now: desk.now(),
      page: data.$1,
      bookings: data.$2,
      onRefresh: reload,
      onClose: (hour) async {
        await desk.api.post('/v1/availability/exceptions', hour.body);
        desk.changes.ring();
      },
      onReopen: (hour) async {
        await desk.api.delete('/v1/availability/exceptions/${hour.closedId}');
        desk.changes.ring();
      },
      onBooking: (booking) =>
          open<void>(context, TrainerSessionPage(desk: desk, booking: booking)),
      onSetHours: () => open<void>(
        context,
        SetHoursPage(desk: desk, template: data.$1.template),
      ),
    ),
  );
}

class HoursView extends StatefulWidget {
  const HoursView({
    required this.now,
    required this.page,
    required this.bookings,
    required this.onClose,
    required this.onReopen,
    required this.onBooking,
    required this.onSetHours,
    this.onRefresh,
    super.key,
  });

  final DateTime now;
  final HoursPage page;
  final List<Booking> bookings;
  final Future<void> Function(OpenHour hour) onClose;
  final Future<void> Function(OpenHour hour) onReopen;
  final ValueChanged<Booking> onBooking;
  final VoidCallback onSetHours;
  final Future<void> Function()? onRefresh;

  @override
  State<HoursView> createState() => _HoursViewState();
}

class _HoursViewState extends State<HoursView> with Acting {
  int _day = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dates = context.dates;
    final days = daysFrom(widget.now, daysAhead);
    final day = days[_day];
    final rows = <(DateTime, Widget)>[
      for (final hour in widget.page.hours)
        if (sameDay(hour.startsAt, day))
          (
            hour.startsAt,
            RecordRow(
              lead: hour.time,
              title: dates.weekday(hour.startsAt),
              sub: hour.isOpen ? l10n.open : l10n.closedThisDate,
              dim: !hour.isOpen,
              // A button, so a stray tap on the row closes nothing.
              trailing: TextButton(
                onPressed: busy
                    ? null
                    : () => act(
                        () => hour.isOpen
                            ? widget.onClose(hour)
                            : widget.onReopen(hour),
                      ),
                child: Text(hour.isOpen ? l10n.close : l10n.openAgain),
              ),
            ),
          ),
      for (final booking in widget.bookings)
        if (booking.isOpen && sameDay(booking.startsAt, day))
          (
            booking.startsAt,
            BookingRow(
              booking: booking,
              title: booking.clientName,
              onTap: () => widget.onBooking(booking),
            ),
          ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    final never = widget.page.template.isEmpty;
    return PageFrame(
      tab: true,
      eyebrow: _day < 7 ? l10n.thisWeek : l10n.nextWeek,
      title: l10n.openHours,
      lead: never ? l10n.noTemplateLead : '',
      error: error,
      onRefresh: widget.onRefresh,
      actions: [
        PrimaryButton(label: l10n.setHours, onPressed: widget.onSetHours),
      ],
      children: [
        DayStrip(
          days: days,
          selected: _day,
          isEmpty: (day) =>
              !widget.page.hours.any((row) => sameDay(row.startsAt, day)) &&
              !widget.bookings.any(
                (row) => row.isOpen && sameDay(row.startsAt, day),
              ),
          onSelected: (next) => setState(() => _day = next),
        ),
        const SizedBox(height: 16),
        for (final (_, row) in rows) row,
        if (rows.isEmpty && !never)
          Text(l10n.noHoursOn(dates.weekday(day)), style: rowQuiet),
      ],
    );
  }
}

/// The weekly template. Saving it publishes it at once: clients see the hours
/// of every coming week.
class SetHoursPage extends StatefulWidget {
  const SetHoursPage({required this.desk, required this.template, super.key});

  final Desk desk;
  final List<TemplateWindow> template;

  @override
  State<SetHoursPage> createState() => _SetHoursPageState();
}

class _SetHoursPageState extends State<SetHoursPage> with Acting {
  late List<TemplateWindow> _template = widget.template;

  Future<void> _save() async {
    final done = await act(
      () => widget.desk.api.put('/v1/availability/template', {
        'windows': [for (final row in _template) row.toJson()],
      }),
    );
    widget.desk.changes.ring();
    if (!done || !mounted) return;
    say(context, context.l10n.hoursPublished);
    Navigator.pop(context);
  }

  Future<void> _edit(int weekday) async {
    final next = await open<List<TemplateWindow>>(
      context,
      DayHoursPage(
        weekday: weekday,
        hours: [
          for (final row in _template)
            if (row.weekday == weekday) row,
        ],
      ),
    );
    if (next == null || !mounted) return;
    setState(() {
      _template = [
        for (final row in _template)
          if (row.weekday != weekday) row,
        ...next,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final changed = !identical(_template, widget.template);
    return PageFrame(
      eyebrow: l10n.setHours,
      title: l10n.weeklyTemplate,
      lead: l10n.weeklyTemplateLead,
      error: error,
      actions: [
        PrimaryButton(
          label: l10n.saveAndPublish,
          onPressed: busy || !changed ? null : _save,
        ),
      ],
      children: [
        // Monday first. The API counts Sunday as 0.
        for (final weekday in const [1, 2, 3, 4, 5, 6, 0])
          LinkRow(
            title: context.dates.weekdayName(weekday),
            sub: _text(l10n, weekday),
            trailing: RowNote(
              _template.any((row) => row.weekday == weekday)
                  ? l10n.change
                  : l10n.add,
              color: AppColors.lime,
            ),
            onTap: () => _edit(weekday),
          ),
      ],
    );
  }

  String _text(AppLocalizations l10n, int weekday) {
    final hours = joinHours(_template, weekday);
    if (hours.isEmpty) return l10n.noHours;
    return hours.map(rangeText).join(', ');
  }
}

String rangeText(TemplateWindow row) => '${row.localStart}–${row.localEnd}';

/// The hours of one weekday. A range becomes sessions of one hour.
class DayHoursPage extends StatefulWidget {
  const DayHoursPage({required this.weekday, required this.hours, super.key});

  final int weekday;
  final List<TemplateWindow> hours;

  @override
  State<DayHoursPage> createState() => _DayHoursPageState();
}

class _DayHoursPageState extends State<DayHoursPage> with Acting {
  late List<TemplateWindow> _hours = widget.hours;
  final _from = TextEditingController();
  final _to = TextEditingController();

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  /// Adds what is typed. Null when the two fields do not make a range.
  List<TemplateWindow>? _withTyped() {
    final from = parseClock(_from.text);
    final to = parseClock(_to.text);
    if (from == null || to == null) {
      refuse(context.l10n.writeHours);
      return null;
    }
    if (from.compareTo(to) >= 0) {
      refuse(context.l10n.endAfterStart);
      return null;
    }
    final added = splitHours(widget.weekday, from, to);
    final clash = _hours.any(
      (row) => added.any(
        (next) =>
            row.localStart.compareTo(next.localEnd) < 0 &&
            next.localStart.compareTo(row.localEnd) < 0,
      ),
    );
    if (clash) {
      refuse(context.l10n.hoursOverlap);
      return null;
    }
    return [..._hours, ...added];
  }

  void _add() {
    final next = _withTyped();
    if (next == null) return;
    setState(() {
      error = null;
      _hours = next;
      _from.clear();
      _to.clear();
    });
  }

  void _done() {
    // Hours that are typed but not added yet are meant too.
    final typed = _from.text.trim().isNotEmpty || _to.text.trim().isNotEmpty;
    final next = typed ? _withTyped() : _hours;
    if (next != null) Navigator.pop(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PageFrame(
      eyebrow: l10n.setHours,
      title: context.dates.weekdayName(widget.weekday),
      lead: l10n.dayHoursLead,
      error: error,
      actions: [PrimaryButton(label: l10n.done, onPressed: _done)],
      children: [
        for (final row in joinHours(_hours, widget.weekday))
          LinkRow(
            title: rangeText(row),
            trailing: RowNote(l10n.remove, color: AppColors.clay),
            onTap: () => setState(() {
              _hours = [
                for (final hour in _hours)
                  if (hour.localStart.compareTo(row.localStart) < 0 ||
                      hour.localEnd.compareTo(row.localEnd) > 0)
                    hour,
              ];
            }),
          ),
        const SizedBox(height: 8),
        AppTextField(
          label: l10n.from,
          hint: '07:00',
          controller: _from,
          keyboardType: TextInputType.datetime,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: l10n.to,
          hint: '09:00',
          controller: _to,
          keyboardType: TextInputType.datetime,
        ),
        TextLink(label: l10n.addHours, onPressed: _add),
      ],
    );
  }
}
