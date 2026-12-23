import 'package:flutter/foundation.dart';

/// Settings that are fixed when the app is built, with `--dart-define`.
abstract final class AppConfig {
  /// `development` or `pilot`.
  static const environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const _apiUrl = String.fromEnvironment('API_URL');

  static String get apiUrl =>
      _apiUrl.isEmpty ? 'http://localhost:8080' : _apiUrl;

  /// Why this build must not start, or null. A build for real people never
  /// falls back to a developer's machine and never sends tokens in the open.
  static String? get problem => problemWith(apiUrl: _apiUrl, strict: strict);

  /// A build for real people.
  static bool get strict => kReleaseMode || environment != 'development';

  static String? problemWith({required String apiUrl, required bool strict}) {
    if (!strict) return null;
    if (apiUrl.isEmpty) return 'API_URL is missing in this build.';
    final uri = Uri.tryParse(apiUrl);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'API_URL must start with https:// in this build.';
    }
    return null;
  }
}
