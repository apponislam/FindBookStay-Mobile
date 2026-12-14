/// Lightweight coordinator connecting HTTP 401 interceptors and Socket.IO
/// revocation listeners to [AuthController] without circular Riverpod imports.
class SessionCoordinator {
  SessionCoordinator._();

  static void Function(String? message)? onSessionExpired;

  static void notifySessionExpired([String? message]) {
    onSessionExpired?.call(message);
  }
}
