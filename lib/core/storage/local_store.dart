import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// What stays on this phone: drafts and choices. Drafts hold private notes, so
/// the app keeps all of it in secure storage.
abstract class LocalStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);

  /// Every value whose key starts with [prefix].
  Future<Map<String, String>> all(String prefix);
}

class SecureLocalStore implements LocalStore {
  const SecureLocalStore();

  static const _storage = FlutterSecureStorage();

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<Map<String, String>> all(String prefix) async {
    final rows = await _storage.readAll();
    return {
      for (final row in rows.entries)
        if (row.key.startsWith(prefix)) row.key: row.value,
    };
  }
}

/// For tests and the catalogue.
class MemoryLocalStore implements LocalStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<Map<String, String>> all(String prefix) async => {
    for (final row in values.entries)
      if (row.key.startsWith(prefix)) row.key: row.value,
  };
}
