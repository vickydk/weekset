import 'package:flutter/material.dart';

import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/page_frame.dart';
import '../../core/widgets/status_chip.dart';
import 'domain/booking.dart';

/// One session in a list or on its own page.
class BookingRow extends StatelessWidget {
  const BookingRow({
    required this.booking,
    required this.title,
    this.sub,
    this.onTap,
    super.key,
  });

  final Booking booking;
  final String title;

  /// The day, when nothing else is given.
  final String? sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget chip;
    if (booking.cover && booking.isOpen) {
      chip = WordChip(label: l10n.chipCover, icon: Icons.swap_horiz);
    } else if (booking.coming && booking.status == SessionStatus.confirmed) {
      chip = WordChip(
        label: l10n.chipComing,
        icon: Icons.check_circle_outline,
        color: AppColors.lime,
      );
    } else {
      chip = StatusChip(status: booking.status);
    }
    return RecordRow(
      lead: booking.time,
      title: title,
      sub: sub ?? context.dates.day(booking.startsAt),
      dim: !booking.isOpen && booking.status != SessionStatus.completed,
      trailing: chip,
      onTap: onTap,
    );
  }
}

/// The next days. A dot under a day would be too quiet, so an empty day is dim.
class DayStrip extends StatelessWidget {
  const DayStrip({
    required this.days,
    required this.selected,
    required this.onSelected,
    this.isEmpty,
    super.key,
  });

  final List<DateTime> days;
  final int selected;
  final ValueChanged<int> onSelected;
  final bool Function(DateTime day)? isEmpty;

  @override
  Widget build(BuildContext context) {
    final dates = context.dates;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, day) in days.indexed)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Semantics(
                button: true,
                selected: index == selected,
                label: '${dates.weekday(day)} ${dates.date(day)}',
                excludeSemantics: true,
                onTap: () => onSelected(index),
                child: Material(
                  color: index == selected ? AppColors.lime : AppColors.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => onSelected(index),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 56,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final (text, size) in [
                            (dates.shortWeekday(day.weekday), 11.0),
                            ('${day.day}', 16.0),
                          ])
                            Text(
                              text,
                              style: TextStyle(
                                color: index == selected
                                    ? AppColors.charcoal
                                    : (isEmpty?.call(day) ?? false)
                                    ? AppColors.muted
                                    : AppColors.paper,
                                fontSize: size,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Midnight of today and the days after it.
List<DateTime> daysFrom(DateTime now, int count) => [
  for (var i = 0; i < count; i++) DateTime(now.year, now.month, now.day + i),
];

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
