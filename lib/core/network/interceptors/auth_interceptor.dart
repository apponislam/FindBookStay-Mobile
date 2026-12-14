import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../api_endpoints.dart';
import '../../storage/token_storage.dart';

/// Interceptor that handles JWT authentication & device session tracking:
/// 1. Attaches `x-device-id` and `Authorization: Bearer <token>` to outgoing requests.
/// 2. Detects immediate backend session revocation (`"Session has been revoked or expired"`).
/// 3. Deduplicates concurrent 401 refreshes using a single-flight Future.
/// 4. Saves rotated `accessToken`, `refreshToken`, `deviceId`, and `user`, then retries once.
/// 5. Clears local auth state and notifies session expiration if refresh fails.
class AuthInterceptor extends QueuedInterceptor {
  static const String _retriedExtraKey = '_retriedAfterRefresh';

  final TokenStorage tokenStorage;
  final Dio dio;
  final Dio? refreshDioOverride;
  final void Function(String? message)? onSessionExpired;
  final void Function(String accessToken, String? deviceId)? onTokensRefreshed;

  Future<String?>? _activeRefreshFuture;

  AuthInterceptor({
    required this.tokenStorage,
    required this.dio,
    this.refreshDioOverride,
    this.onSessionExpired,
    this.onTokensRefreshed,
  });

  static String? _cachedUserAgent;

  static String _resolveUserAgent() {
    if (_cachedUserAgent != null) return _cachedUserAgent!;
    if (kIsWeb) {
      _cachedUserAgent = 'FindBookStay Web';
      return _cachedUserAgent!;
    }
    try {
      if (Platform.isAndroid) {
        _cachedUserAgent = 'FindBookStay Mobile (Android)';
      } else if (Platform.isIOS) {
        _cachedUserAgent = 'FindBookStay Mobile (iOS)';
      } else if (Platform.isWindows) {
        _cachedUserAgent = 'FindBookStay Desktop (Windows)';
      } else if (Platform.isMacOS) {
        _cachedUserAgent = 'FindBookStay Desktop (macOS)';
      } else if (Platform.isLinux) {
        _cachedUserAgent = 'FindBookStay Desktop (Linux)';
      } else {
        _cachedUserAgent = 'FindBookStay Mobile';
      }
    } catch (_) {
      _cachedUserAgent = 'FindBookStay Mobile';
    }
    return _cachedUserAgent!;
  }

  static bool _isPublicAuthEndpoint(String path) {
    return path.contains(ApiEndpoints.authLogin) ||
        path.contains(ApiEndpoints.authRegister) ||
        path.contains(ApiEndpoints.authRefreshToken) ||
        path.contains(ApiEndpoints.authForgotPassword) ||
        path.contains(ApiEndpoints.authVerifyEmail) ||
        path.contains(ApiEndpoints.authResendVerification) ||
        path.contains(ApiEndpoints.authVerifyOtp) ||
        path.contains(ApiEndpoints.authResendOtp) ||
        path.contains(ApiEndpoints.authResetPassword);
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data['message']?.toString() ?? data['error']?.toString();
    }
    if (data is Map) {
      return data['message']?.toString() ?? data['error']?.toString();
    }
    if (data is String && data.isNotEmpty) {
      return data;
    }
    return null;
  }

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Add default JSON headers if missing
    options.headers['Accept'] ??= 'application/json';
    options.headers['Content-Type'] ??= 'application/json';

    if (!kIsWeb) {
      options.headers['User-Agent'] ??= _resolveUserAgent();
    }

    // Always attach persistent device identifier header (x-device-id)
    try {
      final deviceId = await tokenStorage.getOrCreateDeviceId();
      if (deviceId.isNotEmpty) {
        options.headers['x-device-id'] = deviceId;
      }
    } catch (_) {}

    // Attach Bearer token on protected endpoints
    if (!_isPublicAuthEndpoint(options.path)) {
      final token = await tokenStorage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final response = err.response;
    final path = err.requestOptions.path;
    final alreadyRetried = err.requestOptions.extra[_retriedExtraKey] == true;

    if (response?.statusCode == 401 &&
        !_isPublicAuthEndpoint(path) &&
        !alreadyRetried) {
      final serverMessage = _extractServerMessage(response?.data);

      // Immediate revocation check: backend explicitly states session was revoked or expired
      if (serverMessage != null &&
          serverMessage.toLowerCase().contains('session has been revoked or expired')) {
        await tokenStorage.clearAll();
        onSessionExpired?.call(
          'Your session was signed out or expired. Please sign in again.',
        );
        return handler.next(err);
      }

      // Check if an earlier queued 401 request already refreshed the access token
      final failedAuthHeader =
          err.requestOptions.headers['Authorization']?.toString() ?? '';
      final failedToken = failedAuthHeader.startsWith('Bearer ')
          ? failedAuthHeader.substring(7).trim()
          : '';
      final currentStoredToken = await tokenStorage.getAccessToken();

      final String? tokenForRetry;
      if (currentStoredToken != null &&
          currentStoredToken.isNotEmpty &&
          failedToken.isNotEmpty &&
          currentStoredToken != failedToken) {
        tokenForRetry = currentStoredToken;
      } else {
        // Single-flight shared refresh promise to prevent concurrent refresh loops
        tokenForRetry = await _refreshAccessTokenOnce();
      }

      if (tokenForRetry != null && tokenForRetry.isNotEmpty) {
        try {
          final retryOptions = err.requestOptions;
          retryOptions.headers['Authorization'] = 'Bearer $tokenForRetry';
          retryOptions.extra[_retriedExtraKey] = true;

          final deviceId = await tokenStorage.getDeviceId();
          if (deviceId != null && deviceId.isNotEmpty) {
            retryOptions.headers['x-device-id'] = deviceId;
          }

          final retryResponse = await dio.fetch(retryOptions);
          return handler.resolve(retryResponse);
        } catch (retryError) {
          if (retryError is DioException) {
            return handler.next(retryError);
          }
          return handler.next(err);
        }
      }

      // Refresh failed or unavailable -> force local logout
      await tokenStorage.clearAll();
      onSessionExpired?.call(
        'Your session was signed out or expired. Please sign in again.',
      );
    }

    return handler.next(err);
  }

  /// Ensures only one `POST /api/v1/auth/refresh-token` call runs at a time.
  Future<String?> _refreshAccessTokenOnce() {
    final existing = _activeRefreshFuture;
    if (existing != null) {
      return existing;
    }

    final future = _performTokenRefresh().whenComplete(() {
      _activeRefreshFuture = null;
    });
    _activeRefreshFuture = future;
    return future;
  }

  Future<String?> _performTokenRefresh() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (!kIsWeb && (refreshToken == null || refreshToken.isEmpty)) {
      return null;
    }

    try {
      final deviceId = await tokenStorage.getOrCreateDeviceId();

      // Isolated Dio instance so refresh never triggers AuthInterceptor recursively
      final refreshDio = refreshDioOverride ??
          Dio(
            BaseOptions(
              baseUrl: dio.options.baseUrl,
              connectTimeout: dio.options.connectTimeout,
              receiveTimeout: dio.options.receiveTimeout,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                if (deviceId.isNotEmpty) 'x-device-id': deviceId,
                if (!kIsWeb) 'User-Agent': _resolveUserAgent(),
              },
            ),
          );

      final refreshResponse = await refreshDio.post(
        ApiEndpoints.authRefreshToken,
        data: (refreshToken != null && refreshToken.isNotEmpty)
            ? {'refreshToken': refreshToken}
            : null,
        options: Options(
          extra: const {'withCredentials': true},
          headers: {
            if (!kIsWeb && refreshToken != null && refreshToken.isNotEmpty)
              'Cookie': 'refreshToken=$refreshToken',
          },
        ),
      );

      if (refreshResponse.statusCode == 200 && refreshResponse.data != null) {
        final rawData = refreshResponse.data;
        final data = rawData is Map<String, dynamic>
            ? rawData
            : Map<String, dynamic>.from(rawData as Map);
        final nestedData = data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : null;

        final newAccessToken =
            data['accessToken'] as String? ??
            nestedData?['accessToken'] as String?;

        final setCookieHeader =
            refreshResponse.headers['set-cookie']?.join('; ');
        String cookieRefreshToken = '';
        if (setCookieHeader != null) {
          final match =
              RegExp(r'refreshToken=([^;]+)').firstMatch(setCookieHeader);
          if (match != null) {
            cookieRefreshToken = match.group(1) ?? '';
          }
        }

        final newRefreshToken = cookieRefreshToken.isNotEmpty
            ? cookieRefreshToken
            : data['refreshToken'] as String? ??
                nestedData?['refreshToken'] as String? ??
                (refreshToken ?? '');

        final returnedDeviceId =
            data['deviceId']?.toString() ??
            nestedData?['deviceId']?.toString();
        if (returnedDeviceId != null && returnedDeviceId.isNotEmpty) {
          await tokenStorage.saveDeviceId(returnedDeviceId);
        }

        final userMap = nestedData?['user'] is Map
            ? Map<String, dynamic>.from(nestedData!['user'] as Map)
            : data['user'] is Map
                ? Map<String, dynamic>.from(data['user'] as Map)
                : null;
        if (userMap != null) {
          await tokenStorage.saveUserRaw(userMap);
        }

        if (newAccessToken != null && newAccessToken.isNotEmpty) {
          await tokenStorage.saveTokens(
            accessToken: newAccessToken,
            refreshToken: newRefreshToken,
          );
          onTokensRefreshed?.call(
            newAccessToken,
            returnedDeviceId ?? deviceId,
          );
          return newAccessToken;
        }
      }
    } catch (e) {
      debugPrint('⚠️ [AuthInterceptor] Token refresh failed: $e');
    }
    return null;
  }
}
