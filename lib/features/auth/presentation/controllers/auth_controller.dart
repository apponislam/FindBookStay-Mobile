import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/services/session_coordinator.dart';
import '../../../../core/services/socket_service.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../services/notification_service.dart';
import '../../data/models/device_session_model.dart';
import '../../data/models/register_request.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/auth_state.dart';
import '../providers/auth_providers.dart';

/// Riverpod Notifier orchestrating authentication business logic, device sessions,
/// and real-time revocation state.
class AuthController extends Notifier<AuthState> {
  late final AuthRepository _authRepository;
  late final TokenStorage _tokenStorage;
  bool _isHandlingRevocation = false;

  @override
  AuthState build() {
    _authRepository = ref.watch(authRepositoryProvider);
    _tokenStorage = ref.watch(tokenStorageProvider);

    SessionCoordinator.onSessionExpired = handleSessionRevoked;
    ref.onDispose(() {
      if (SessionCoordinator.onSessionExpired == handleSessionRevoked) {
        SessionCoordinator.onSessionExpired = null;
      }
      SocketService.instance.disconnect();
    });

    Future.microtask(() => checkAuthStatus());
    return AuthState.initial();
  }

  /// Connects the authenticated Socket.IO client to listen for `session_revoked`.
  Future<void> _connectSocketIfAuthenticated(UserModel user) async {
    if (user.isGuest || user.id.isEmpty) return;
    try {
      final accessToken = await _tokenStorage.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;
      final deviceId = await _tokenStorage.getOrCreateDeviceId();

      SocketService.instance.connect(
        accessToken: accessToken,
        userId: user.id,
        deviceId: deviceId,
        onSessionRevoked: (payload) {
          handleSessionRevoked(payload.message);
        },
      );
    } catch (e) {
      debugPrint('⚠️ [AuthController] Socket connect skipped: $e');
    }
  }

  /// Immediate forced sign-out triggered by HTTP 401 revocation/refresh failure
  /// or real-time Socket.IO `session_revoked` event.
  Future<void> handleSessionRevoked([String? message]) async {
    if (_isHandlingRevocation) return;
    _isHandlingRevocation = true;

    final wasLoggedIn =
        state.isAuthenticated ||
        (state.user != null && !state.user!.isGuest) ||
        AuthService.instance.isLoggedIn;

    try {
      SocketService.instance.disconnect();
      await _authRepository.clearLocalSession();
      try {
        await NotificationService.instance.unregisterDevice();
      } catch (_) {}

      if (ref.mounted) {
        state = AuthState.unauthenticated();
        _syncWithAuthService(UserModel.guest, isLoggedIn: false);
      }

      if (wasLoggedIn) {
        AppNavigator.showToast(
          (message != null && message.trim().isNotEmpty)
              ? message
              : 'Your session was signed out or expired. Please sign in again.',
        );
        AppNavigator.redirectToSignIn();
      }
    } finally {
      _isHandlingRevocation = false;
    }
  }

  /// Initialize and check persistent session on launch
  Future<void> checkAuthStatus() async {
    state = AuthState.loading(state.user);
    try {
      // Ensure stable persistent device ID is initialized early
      await _tokenStorage.getOrCreateDeviceId().catchError((_) => '');

      final isAuth = await _authRepository.isAuthenticated();
      if (!ref.mounted) return;
      if (isAuth) {
        final cachedUser = await _authRepository.getCachedUser();
        if (!ref.mounted) return;
        if (cachedUser != null) {
          state = AuthState.authenticated(cachedUser);
          _syncWithAuthService(cachedUser, isLoggedIn: true);
          _connectSocketIfAuthenticated(cachedUser);

          // Synchronize FCM token in background if user is returning
          NotificationService.instance.getFcmToken().then((token) {
            if (token != null && token.isNotEmpty) {
              _authRepository.registerFcmToken(token).catchError((_) {});
            }
          }).catchError((_) {});

          // Fetch fresh profile from server in background to keep data current
          _authRepository.getCurrentUser().then((freshUser) {
            if (ref.mounted) {
              state = AuthState.authenticated(freshUser);
              _syncWithAuthService(freshUser, isLoggedIn: true);
              _connectSocketIfAuthenticated(freshUser);
            }
          }).catchError((_) {});
          return;
        } else {
          // No cached user but auth tokens exist (e.g. from cookies/refresh token)
          try {
            final serverUser = await _authRepository.getCurrentUser();
            if (!ref.mounted) return;
            state = AuthState.authenticated(serverUser);
            _syncWithAuthService(serverUser, isLoggedIn: true);
            _connectSocketIfAuthenticated(serverUser);
            return;
          } catch (_) {}
        }
      }
      if (!ref.mounted) return;
      state = AuthState.unauthenticated();
      _syncWithAuthService(UserModel.guest, isLoggedIn: false);
    } catch (_) {
      if (!ref.mounted) return;
      state = AuthState.unauthenticated();
      _syncWithAuthService(UserModel.guest, isLoggedIn: false);
    }
  }

  /// User login with email and password, sending FCM token to backend
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = AuthState.loading(state.user);
    try {
      // 1. Fetch current FCM token
      String? fcmToken;
      try {
        fcmToken = await NotificationService.instance.getFcmToken();
        debugPrint('🔔 [FCM] Device token captured for login: $fcmToken');
      } catch (e) {
        debugPrint('⚠️ [FCM] Token retrieval before login notice: $e');
      }

      // 2. Authenticate user with credentials and optional fcmToken
      final user = await _authRepository.login(
        email: email,
        password: password,
        fcmToken: fcmToken,
      );

      if (!ref.mounted) return true;
      state = AuthState.authenticated(user);
      _syncWithAuthService(user, isLoggedIn: true);
      _connectSocketIfAuthenticated(user);

      // 3. Ensure token is registered on the dedicated endpoint as well
      if (fcmToken != null && fcmToken.isNotEmpty) {
        _authRepository.registerFcmToken(fcmToken).catchError((e) {
          debugPrint('⚠️ [FCM] Secondary token registration notice: $e');
        });
      } else {
        // Retry capturing FCM token in background if not ready before login
        try {
          NotificationService.instance.getFcmToken().then((lateToken) {
            if (lateToken != null && lateToken.isNotEmpty) {
              _authRepository.registerFcmToken(lateToken).catchError((_) {});
            }
          }).catchError((_) {});
        } catch (_) {}
      }

      return true;
    } on AppException catch (e) {
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = AuthState.error('An unexpected error occurred during sign in.', state.user);
      return false;
    }
  }

  /// User registration matching FindBookStay-Backend
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? role,
    String? profileImage,
    AddressModel? presentAddress,
    AddressModel? permanentAddress,
    String? referredBy,
  }) async {
    state = AuthState.loading(state.user);
    try {
      final user = await _authRepository.register(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
        profileImage: profileImage,
        presentAddress: presentAddress,
        permanentAddress: permanentAddress,
        referredBy: referredBy,
      );

      if (!ref.mounted) return true;
      state = AuthState.authenticated(user);
      _syncWithAuthService(user, isLoggedIn: true);
      _connectSocketIfAuthenticated(user);
      return true;
    } on AppException catch (e) {
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = AuthState.error('An unexpected error occurred during registration.', state.user);
      return false;
    }
  }

  /// Sign out, cleaning up device token and socket connection
  Future<void> logout() async {
    state = AuthState.loading(state.user);
    try {
      SocketService.instance.disconnect();
      String? fcmToken;
      try {
        fcmToken = NotificationService.instance.fcmToken;
      } catch (_) {}
      await _authRepository.logout(fcmToken: fcmToken);
      try {
        await NotificationService.instance.unregisterDevice();
      } catch (_) {}
    } finally {
      if (ref.mounted) {
        state = AuthState.unauthenticated();
        _syncWithAuthService(UserModel.guest, isLoggedIn: false);
      }
    }
  }

  /// Forgot password initiation
  Future<bool> forgotPassword(String email) async {
    state = AuthState.loading(state.user);
    try {
      await _authRepository.forgotPassword(email);
      if (!ref.mounted) return true;
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return true;
    } on AppException catch (e) {
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    }
  }

  /// Resend verification or password reset OTP
  Future<bool> resendCode({
    required String email,
    required bool isRegistrationFlow,
  }) async {
    try {
      if (isRegistrationFlow) {
        await _authRepository.resendVerificationEmail(email);
      } else {
        await _authRepository.resendOtp(email);
      }
      return true;
    } on AppException catch (e) {
      debugPrint('❌ [resendCode Error]: ${e.message} | User Msg: ${e.userMessage}');
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    } catch (e, stack) {
      debugPrint('❌ [resendCode Unknown Error]: $e\n$stack');
      if (!ref.mounted) return false;
      state = AuthState.error('Failed to resend code: $e', state.user);
      return false;
    }
  }

  /// Verify email with 6-digit OTP code (Registration flow)
  Future<bool> verifyEmail({
    required String email,
    required String otp,
  }) async {
    state = AuthState.loading(state.user);
    try {
      final isValid = await _authRepository.verifyEmail(email: email, otp: otp);
      if (!ref.mounted) return isValid;
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return isValid;
    } on AppException catch (e) {
      debugPrint('❌ [verifyEmail Error]: ${e.message} | User Msg: ${e.userMessage}');
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    } catch (e, stack) {
      debugPrint('❌ [verifyEmail Unknown Error]: $e\n$stack');
      if (!ref.mounted) return false;
      state = AuthState.error('Failed to verify code: $e', state.user);
      return false;
    }
  }

  /// OTP verification (Password reset flow)
  Future<bool> verifyOtp({
    required String email,
    required String otp,
  }) async {
    state = AuthState.loading(state.user);
    try {
      final isValid = await _authRepository.verifyOtp(email: email, otp: otp);
      if (!ref.mounted) return isValid;
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return isValid;
    } on AppException catch (e) {
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    }
  }

  /// Password reset
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    required String otp,
  }) async {
    state = AuthState.loading(state.user);
    try {
      await _authRepository.resetPassword(
        email: email,
        newPassword: newPassword,
        otp: otp,
      );
      if (!ref.mounted) return true;
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return true;
    } on AppException catch (e) {
      if (!ref.mounted) return false;
      state = AuthState.error(e.userMessage, state.user);
      return false;
    }
  }

  /// Toggle user role (Tenant vs Host)
  Future<void> toggleRole() async {
    final currentUser = state.user;
    if (currentUser == null || currentUser.isGuest) return;

    final newRole = currentUser.role.contains('Tenant')
        ? 'Host & Turf Owner'
        : 'Tenant & Player';

    final updatedUser = currentUser.copyWith(role: newRole);
    await _authRepository.saveUserProfile(updatedUser);

    if (!ref.mounted) return;
    state = AuthState.authenticated(updatedUser);
    _syncWithAuthService(updatedUser, isLoggedIn: true);
  }

  /// Fetch fresh profile from GET /api/v1/auth/me
  Future<UserModel?> fetchCurrentUser() async {
    try {
      final user = await _authRepository.getCurrentUser();
      if (!ref.mounted) return user;
      state = AuthState.authenticated(user);
      _syncWithAuthService(user, isLoggedIn: true);
      return user;
    } catch (e) {
      debugPrint('Error fetching current user: $e');
      return state.user;
    }
  }

  /// Update profile via PATCH /api/v1/auth/profile
  Future<UserModel> updateProfile(
    Map<String, dynamic> data, {
    String? imageFilePath,
  }) async {
    state = AuthState.loading(state.user);
    try {
      final updatedUser = await _authRepository.updateProfile(
        data,
        imageFilePath: imageFilePath,
      );
      if (!ref.mounted) return updatedUser;
      state = AuthState.authenticated(updatedUser);
      _syncWithAuthService(updatedUser, isLoggedIn: true);
      return updatedUser;
    } on AppException catch (e) {
      if (!ref.mounted) rethrow;
      state = AuthState.error(e.userMessage, state.user);
      rethrow;
    } catch (e) {
      if (!ref.mounted) rethrow;
      state = AuthState.error('Failed to update profile. Please try again.', state.user);
      rethrow;
    }
  }

  /// Fetch active device sessions via `GET /api/v1/auth/sessions`
  Future<List<DeviceSessionModel>> getActiveSessions() async {
    return await _authRepository.getSessions();
  }

  /// Revoke a specific device session via `DELETE /api/v1/auth/sessions/:deviceId`
  /// If revoking the current device, triggers local sign out and redirect to Sign In.
  Future<void> terminateSession(
    String deviceId, {
    bool isCurrentDevice = false,
  }) async {
    final currentDeviceId = await _authRepository.getCurrentDeviceId();
    final revokingSelf =
        isCurrentDevice ||
        (currentDeviceId != null &&
            currentDeviceId.isNotEmpty &&
            currentDeviceId == deviceId);

    await _authRepository.terminateSession(deviceId);

    if (revokingSelf) {
      await handleSessionRevoked(
        'This device session has been terminated. Please sign in again.',
      );
    }
  }

  /// Revoke all active device sessions via `POST /api/v1/auth/sessions/terminate-all`
  /// and trigger local sign out and redirect to Sign In.
  Future<void> terminateAllSessions() async {
    await _authRepository.terminateAllSessions();
    await handleSessionRevoked(
      'All active sessions have been terminated. Please sign in again.',
    );
  }

  /// Clear any error message
  void clearError() {
    if (state.hasError) {
      state = state.copyWith(errorMessage: null);
    }
  }

  /// Bi-directional sync with [AuthService] for backward compatibility with existing tests
  void _syncWithAuthService(UserModel user, {required bool isLoggedIn}) {
    try {
      if (isLoggedIn) {
        AuthService.instance.signIn(
          name: user.name,
          email: user.email,
          role: user.role,
          phone: user.phone,
          avatar: user.avatarUrl ?? user.profileImage,
        ).catchError((_) {});
      } else {
        AuthService.instance.signOut().catchError((_) {});
      }
    } catch (_) {}
  }
}
