import '../../core/network/backend.dart';
import 'session_controller.dart';

/// Sends a page's calls as the signed-in person, in one center.
class SessionBackend extends Backend {
  SessionBackend(this.session, {required this.centerId, this.branchId});

  final SessionController session;
  final String centerId;
  final String? branchId;

  @override
  Backend atBranch(String branchId) =>
      SessionBackend(session, centerId: centerId, branchId: branchId);

  @override
  Future<Map<String, dynamic>> send(
    String method,
    String path, [
    Object? body,
  ]) => session.api.call(
    method,
    path,
    accessToken: session.accessToken ?? '',
    centerId: centerId,
    branchId: branchId,
    body: body,
  );
}
