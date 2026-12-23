const _weekdays = {
  'en': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
  'id': ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
};
const _weekdayNames = {
  'en': [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ],
  'id': ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
};
const _months = {
  'en': [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  'id': [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ],
};
const _shortMonths = {
  'en': [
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
  ],
  'id': [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ],
};

String _two(int value) => value.toString().padLeft(2, '0');

/// Dates and numbers in the language of the app, always in the phone's time.
class Dates {
  const Dates(this.language);

  final String language;

  List<String> _of(Map<String, List<String>> words) =>
      words[language] ?? words['en']!;

  /// "Fri 25 Dec". An empty or broken date gives an empty label.
  String day(DateTime? day) => day == null
      ? ''
      : '${shortWeekday(day.weekday)} ${day.day} '
            '${_of(_shortMonths)[day.month - 1]}';

  /// The local day of an instant or a date from the API.
  String dayOf(String? iso) => day(DateTime.tryParse(iso ?? '')?.toLocal());

  /// "Friday". Monday is 1.
  String weekday(DateTime day) => _of(_weekdayNames)[day.weekday - 1];

  /// The name of a template weekday. Sunday is 0.
  String weekdayName(int sundayFirst) =>
      _of(_weekdayNames)[(sundayFirst + 6) % 7];

  /// "Mon 21 Dec – Sun 27 Dec".
  String weekOf(DateTime monday) =>
      '${day(monday)} – '
      '${day(DateTime(monday.year, monday.month, monday.day + 6))}';

  String shortWeekday(int weekday) => _of(_weekdays)[weekday - 1];

  /// "31 March".
  String date(DateTime day) => '${day.day} ${_of(_months)[day.month - 1]}';

  String dateOf(String iso) {
    final day = DateTime.tryParse(iso);
    return day == null ? '' : date(day);
  }

  /// "Mon 21 Dec, 07:00".
  String moment(DateTime at) => '${day(at)}, ${hourOf(at)}';

  /// "47.5" in English and "47,5" in Bahasa Indonesia.
  String number(String raw) =>
      language == 'id' ? raw.replaceAll('.', ',') : raw;
}

/// "07:00".
String hourOf(DateTime at) => '${_two(at.hour)}:${_two(at.minute)}';

/// "Fri 25 Dec". An empty or broken date gives an empty label.
String dayLabel(DateTime? day) => const Dates('en').day(day);

/// The local day of an instant from the API.
String dayLabelOf(String? iso) => const Dates('en').dayOf(iso);

/// "2026-12-25", the calendar date the person reads on the screen.
String localDate(DateTime instant) {
  final local = instant.toLocal();
  return '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-${_two(local.day)}';
}

/// "Fri 25 Dec, 07:05" for an edit time.
String momentLabel(String? iso) {
  final at = DateTime.tryParse(iso ?? '')?.toLocal();
  return at == null ? '' : const Dates('en').moment(at);
}

/// "2026-12-25T07:00:00Z", the way the API reads an instant.
String stamp(DateTime at) {
  final utc = at.toUtc();
  return '${utc.year.toString().padLeft(4, '0')}-${_two(utc.month)}-${_two(utc.day)}'
      'T${_two(utc.hour)}:${_two(utc.minute)}:${_two(utc.second)}Z';
}
