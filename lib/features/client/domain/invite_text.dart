final _linkToken = RegExp(r'(?<![0-9a-fA-F])[0-9a-f]{32}(?![0-9a-fA-F])');

/// The code of a trainer's invite inside a code, a link, or a whole pasted message.
/// Null when there is none, and then the text can be a center's code.
String? trainerInviteIn(String text) => _linkToken.firstMatch(text)?.group(0);
