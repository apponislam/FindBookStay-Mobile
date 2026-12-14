import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../config/env_config.dart';

/// Payload emitted by the backend `"session_revoked"` Socket.IO event.
class SessionRevokedPayload {
  final String userId;
  final String? deviceId;
  final bool allDevices;
  final String reason;
  final String message;

  const SessionRevokedPayload({
    required this.userId,
    this.deviceId,
    required this.allDevices,
    required this.reason,
    required this.message,
  });

  factory SessionRevokedPayload.fromDynamic(dynamic raw) {
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      return SessionRevokedPayload(
        userId: map['userId']?.toString() ?? '',
        deviceId: map['deviceId']?.toString(),
        allDevices: map['allDevices'] == true,
        reason: map['reason']?.toString() ?? 'SESSION_REVOKED',
        message: map['message']?.toString() ??
            'Your session was signed out or expired. Please sign in again.',
      );
    }
    return const SessionRevokedPayload(
      userId: '',
      allDevices: false,
      reason: 'SESSION_REVOKED',
      message: 'Your session was signed out or expired. Please sign in again.',
    );
  }
}

typedef SessionRevokedCallback = void Function(SessionRevokedPayload payload);

/// Singleton Socket.IO service handling authenticated real-time connection and
/// instant forced sign-out when the backend emits `"session_revoked"`.
class SocketService {
  SocketService._internal();

  static final SocketService instance = SocketService._internal();

  io.Socket? _socket;
  String? _currentAccessToken;
  String? _currentUserId;
  String? _currentDeviceId;
  SessionRevokedCallback? _onSessionRevoked;

  bool get isConnected => _socket?.connected ?? false;

  /// Connects (or reconnects with fresh credentials) to the backend Socket.IO server.
  void connect({
    required String accessToken,
    required String userId,
    String? deviceId,
    required SessionRevokedCallback onSessionRevoked,
  }) {
    if (accessToken.isEmpty || userId.isEmpty) return;

    _onSessionRevoked = onSessionRevoked;
    _currentDeviceId = deviceId;

    // Avoid tearing down an active socket if token/user have not changed
    if (_socket != null &&
        _currentAccessToken == accessToken &&
        _currentUserId == userId) {
      if (!(_socket!.connected)) {
        _socket!.connect();
      }
      return;
    }

    disconnect();

    _currentAccessToken = accessToken;
    _currentUserId = userId;
    _currentDeviceId = deviceId;

    final origin = EnvConfig.serverOrigin;
    final options = io.OptionBuilder()
        .setTransports(['websocket', 'polling'])
        .setAuth({'token': accessToken})
        .setExtraHeaders({
          'Authorization': 'Bearer $accessToken',
          if (deviceId != null && deviceId.isNotEmpty) 'x-device-id': deviceId,
        })
        .enableForceNew()
        .disableAutoConnect()
        .build();

    final socket = io.io(origin, options);
    _socket = socket;

    socket.onConnect((_) {
      debugPrint('🔌 [Socket.IO] Connected (${socket.id}) for user $_currentUserId');
      if (_currentUserId != null && _currentUserId!.isNotEmpty) {
        socket.emit('join_user_room', _currentUserId);
      }
    });

    socket.onDisconnect((reason) {
      debugPrint('🔌 [Socket.IO] Disconnected: $reason');
    });

    socket.onConnectError((err) {
      debugPrint('⚠️ [Socket.IO] Connect error: $err');
    });

    socket.on('session_revoked', (data) {
      debugPrint('🚨 [Socket.IO] session_revoked received: $data');
      final payload = SessionRevokedPayload.fromDynamic(data);

      if (shouldHandleRevocation(payload, _currentDeviceId)) {
        _onSessionRevoked?.call(payload);
      }
    });

    socket.connect();
  }

  /// Evaluates whether a `"session_revoked"` event applies to this device.
  static bool shouldHandleRevocation(
    SessionRevokedPayload payload,
    String? currentDeviceId,
  ) {
    if (payload.allDevices) return true;
    final targetId = payload.deviceId?.trim();
    final localId = currentDeviceId?.trim();
    return targetId != null &&
        targetId.isNotEmpty &&
        localId != null &&
        localId.isNotEmpty &&
        targetId == localId;
  }

  /// Updates the stored `deviceId` used for matching incoming `session_revoked` events.
  void updateDeviceId(String? deviceId) {
    if (deviceId != null && deviceId.isNotEmpty) {
      _currentDeviceId = deviceId;
    }
  }

  /// Updates the JWT token on token refresh and refreshes the socket handshake.
  void updateToken(String accessToken, {String? deviceId}) {
    if (deviceId != null && deviceId.isNotEmpty) {
      _currentDeviceId = deviceId;
    }
    if (_currentUserId != null &&
        _currentUserId!.isNotEmpty &&
        _onSessionRevoked != null) {
      connect(
        accessToken: accessToken,
        userId: _currentUserId!,
        deviceId: _currentDeviceId,
        onSessionRevoked: _onSessionRevoked!,
      );
    }
  }

  /// Disconnects and disposes the active Socket.IO client cleanly.
  void disconnect() {
    final socket = _socket;
    _socket = null;
    _currentAccessToken = null;
    _currentUserId = null;
    if (socket != null) {
      try {
        socket.clearListeners();
        socket.disconnect();
        socket.dispose();
      } catch (e) {
        debugPrint('SocketService.disconnect notice: $e');
      }
    }
  }
}
