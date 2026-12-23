/// The timezone name for a phone's offset, for the places Weekset starts in.
/// Empty for any other offset, and then the PT types it.
String timezoneFor(Duration offset) => switch (offset.inMinutes) {
  420 => 'Asia/Jakarta',
  480 => 'Asia/Makassar',
  540 => 'Asia/Jayapura',
  _ => '',
};
