import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/primary_button.dart';
import 'availability_week.dart';

const _days = {
  DateTime.monday: 'Monday',
  DateTime.tuesday: 'Tuesday',
  DateTime.wednesday: 'Wednesday',
  DateTime.thursday: 'Thursday',
  DateTime.friday: 'Friday',
  DateTime.saturday: 'Saturday',
  DateTime.sunday: 'Sunday',
};

/// "7:00" and "07:00" become "07:00". Null when it is not a time.
String? parseClock(String raw) {
  final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(raw.trim());
  if (match == null) return null;
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  if (hour > 23 || minute > 59) return null;
  return '${match.group(1)!.padLeft(2, '0')}:${match.group(2)}';
}

/// Asks for one weekly window. It pops a [TemplateWindow], or null when the PT
/// leaves. The dialog owns its fields, because it is still on the screen for a
/// moment after it closes.
class AddHoursDialog extends StatefulWidget {
  const AddHoursDialog({this.existing = const [], super.key});

  /// The windows that are saved already. A new one cannot overlap them.
  final List<TemplateWindow> existing;

  @override
  State<AddHoursDialog> createState() => _AddHoursDialogState();
}

class _AddHoursDialogState extends State<AddHoursDialog> {
  final _start = TextEditingController(text: '07:00');
  final _end = TextEditingController(text: '08:00');
  int _weekday = DateTime.monday;
  String? _error;

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  void _save() {
    final start = parseClock(_start.text);
    final end = parseClock(_end.text);
    if (start == null || end == null) {
      setState(() => _error = 'Write the time like 07:00.');
      return;
    }
    if (end.compareTo(start) <= 0) {
      setState(() => _error = 'The end is after the start.');
      return;
    }
    // The API counts Sunday as 0.
    final weekday = _weekday % 7;
    final overlaps = widget.existing.any(
      (window) =>
          window.weekday == weekday &&
          start.compareTo(window.localEnd) < 0 &&
          window.localStart.compareTo(end) < 0,
    );
    if (overlaps) {
      setState(() => _error = 'You already have hours at that time.');
      return;
    }
    Navigator.pop(
      context,
      TemplateWindow(weekday: weekday, localStart: start, localEnd: end),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      scrollable: true,
      title: const Text('Add hours', style: TextStyle(color: AppColors.paper)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButton<int>(
            value: _weekday,
            dropdownColor: AppColors.card,
            items: [
              for (final day in _days.entries)
                DropdownMenuItem(value: day.key, child: Text(day.value)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _weekday = value);
            },
          ),
          AppTextField(label: 'Start', hint: '07:00', controller: _start),
          const SizedBox(height: 12),
          AppTextField(label: 'End', hint: '08:00', controller: _end),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.clay)),
          ],
        ],
      ),
      actions: [PrimaryButton(label: 'Save hours', onPressed: _save)],
    );
  }
}
