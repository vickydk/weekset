/// The API, seen from a signed-in page. The center, the branch and the session
/// are added on the way.
abstract class Backend {
  /// An empty answer is an empty map. Throws an `AuthException` with the API's
  /// code when it is refused.
  Future<Map<String, dynamic>> send(String method, String path, [Object? body]);

  /// The same person at another branch. Only a center account needs it.
  Backend atBranch(String branchId) => this;
}

extension BackendCalls on Backend {
  Future<Map<String, dynamic>> get(String path) => send('GET', path);
  Future<Map<String, dynamic>> post(String path, [Object? body]) =>
      send('POST', path, body);
  Future<Map<String, dynamic>> put(String path, Object body) =>
      send('PUT', path, body);
  Future<Map<String, dynamic>> patch(String path, Object body) =>
      send('PATCH', path, body);
  Future<Map<String, dynamic>> delete(String path) => send('DELETE', path);
}

/// The rows of a list in an answer.
List<Map<String, dynamic>> rowsOf(Map<String, dynamic> json, String key) => [
  for (final row in json[key] as List<dynamic>? ?? const [])
    row as Map<String, dynamic>,
];
