const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _two(int value) => value.toString().padLeft(2, '0');

/// "Fri 25 Dec". An empty or broken date gives an empty label.
String dayLabel(DateTime? day) {
  if (day == null) return '';
  return '${_weekdays[day.weekday - 1]} ${day.day} ${_months[day.month - 1]}';
}

/// The local day of an instant from the API.
String dayLabelOf(String? iso) =>
    dayLabel(DateTime.tryParse(iso ?? '')?.toLocal());

/// "2026-12-25", the calendar date the person reads on the screen.
String localDate(DateTime instant) {
  final local = instant.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-${_two(local.day)}';
}

/// "Fri 25 Dec, 07:05" for an edit time.
String momentLabel(String? iso) {
  final at = DateTime.tryParse(iso ?? '')?.toLocal();
  if (at == null) return '';
  return '${dayLabel(at)}, ${_two(at.hour)}:${_two(at.minute)}';
}
