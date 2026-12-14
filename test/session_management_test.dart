import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:findbookstay/core/network/api_endpoints.dart';
import 'package:findbookstay/core/network/interceptors/auth_interceptor.dart';
import 'package:findbookstay/core/services/socket_service.dart';
import 'package:findbookstay/core/storage/token_storage.dart';
import 'package:findbookstay/features/auth/data/models/auth_response_model.dart';
import 'package:findbookstay/features/auth/data/models/device_session_model.dart';
import 'package:findbookstay/features/auth/data/models/user_model.dart';
import 'package:findbookstay/features/auth/data/repositories/auth_repository.dart';
import 'package:findbookstay/features/auth/data/models/register_request.dart';
import 'package:findbookstay/features/auth/presentation/providers/auth_providers.dart';
import 'package:findbookstay/l10n/app_localizations.dart';
import 'package:findbookstay/screens/profile/active_sessions_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeHttpAdapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions options) handler;

  _FakeHttpAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class _SessionMockAuthRepository implements AuthRepository {
  final List<DeviceSessionModel> sessions;
  String? terminatedDeviceId;
  bool terminatedAll = false;

  _SessionMockAuthRepository({required this.sessions});

  @override
  Future<List<DeviceSessionModel>> getSessions() async => sessions;

  @override
  Future<void> terminateSession(String deviceId) async {
    terminatedDeviceId = deviceId;
  }

  @override
  Future<void> terminateAllSessions() async {
    terminatedAll = true;
  }

  @override
  Future<void> clearLocalSession() async {}

  @override
  Future<String?> getCurrentDeviceId() async => 'dev_current_1';

  @override
  Future<UserModel> login({
    required String email,
    required String password,
    String? fcmToken,
  }) async =>
      UserModel.defaultUser;

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? role,
    String? profileImage,
    AddressModel? presentAddress,
    AddressModel? permanentAddress,
    String? referredBy,
  }) async =>
      UserModel.defaultUser;

  @override
  Future<void> logout({String? fcmToken}) async {}

  @override
  Future<void> registerFcmToken(String fcmToken) async {}

  @override
  Future<void> removeFcmToken(String fcmToken) async {}

  @override
  Future<UserModel?> getCachedUser() async => UserModel.defaultUser;

  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<bool> verifyOtp({required String email, required String otp}) async =>
      true;

  @override
  Future<void> resendOtp(String email) async {}

  @override
  Future<bool> verifyEmail({required String email, required String otp}) async =>
      true;

  @override
  Future<void> resendVerificationEmail(String email) async {}

  @override
  Future<void> resetPassword({
    required String email,
    required String newPassword,
    required String otp,
  }) async {}

  @override
  Future<UserModel> saveUserProfile(UserModel user) async => user;

  @override
  Future<UserModel> getCurrentUser() async => UserModel.defaultUser;

  @override
  Future<UserModel> updateProfile(
    Map<String, dynamic> data, {
    String? imageFilePath,
  }) async =>
      UserModel.defaultUser;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Persistent Device ID & AuthResponse Parsing Tests', () {
    test('Generates stable fbs_device_id and preserves it across clearAll()',
        () async {
      final storage = SharedPrefsTokenStorage();
      final id1 = await storage.getOrCreateDeviceId();
      final id2 = await storage.getOrCreateDeviceId();

      expect(id1, isNotEmpty);
      expect(id1, equals(id2));

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('fbs_device_id'), equals(id1));

      await storage.saveTokens(
        accessToken: 'acc_1',
        refreshToken: 'ref_1',
      );
      await storage.clearAll();

      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getDeviceId(), equals(id1));
    });

    test('AuthResponseModel parses accessToken, deviceId, and cookie refreshToken',
        () {
      final response = Response(
        requestOptions: RequestOptions(path: ApiEndpoints.authLogin),
        statusCode: 200,
        headers: Headers.fromMap({
          'set-cookie': [
            'refreshToken=cookie_refresh_xyz; Path=/; HttpOnly; SameSite=Strict'
          ],
        }),
        data: {
          'success': true,
          'data': {
            'user': {
              '_id': 'u_1',
              'name': 'Appon Islam',
              'email': 'appon@example.com',
              'role': 'USER',
            },
            'accessToken': 'jwt_access_abc',
            'deviceId': 'backend_dev_123',
          },
        },
      );

      final parsed = AuthResponseModel.fromResponse(response);
      expect(parsed.user.id, equals('u_1'));
      expect(parsed.tokens.accessToken, equals('jwt_access_abc'));
      expect(parsed.tokens.refreshToken, equals('cookie_refresh_xyz'));
      expect(parsed.deviceId, equals('backend_dev_123'));
    });
  });

  group('AuthInterceptor x-device-id & 401 Session Revocation Tests', () {
    test('Attaches x-device-id on outgoing requests', () async {
      final storage = SharedPrefsTokenStorage();
      await storage.saveDeviceId('persistent-device-999');

      String? capturedDeviceId;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      dio.httpClientAdapter = _FakeHttpAdapter((options) async {
        capturedDeviceId = options.headers['x-device-id']?.toString();
        return ResponseBody.fromString(
          jsonEncode({'success': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        AuthInterceptor(tokenStorage: storage, dio: dio),
      );

      await dio.post(ApiEndpoints.authLogin, data: {'email': 'a@b.com'});
      expect(capturedDeviceId, equals('persistent-device-999'));
    });

    test(
        'Immediately revokes local session when 401 says "Session has been revoked or expired"',
        () async {
      final storage = SharedPrefsTokenStorage();
      await storage.saveTokens(
        accessToken: 'revoked_access',
        refreshToken: 'valid_looking_refresh',
      );
      await storage.saveDeviceId('dev_1');

      String? expiredMsg;
      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      dio.httpClientAdapter = _FakeHttpAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({
            'success': false,
            'message':
                'Authentication failed: Session has been revoked or expired. Please sign in again.',
          }),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          dio: dio,
          onSessionExpired: (msg) => expiredMsg = msg,
        ),
      );

      await expectLater(
        () => dio.get(ApiEndpoints.authMe),
        throwsA(isA<DioException>()),
      );

      expect(expiredMsg, isNotNull);
      expect(await storage.getAccessToken(), isNull);
      expect(await storage.getDeviceId(), equals('dev_1'));
    });

    test(
        'Refreshes token once on concurrent 401s, saves rotated tokens & deviceId, and retries',
        () async {
      final storage = SharedPrefsTokenStorage();
      await storage.saveTokens(
        accessToken: 'expired_access',
        refreshToken: 'old_refresh_1',
      );
      await storage.saveDeviceId('dev_1');

      int refreshCalls = 0;
      String? refreshedTokenCallback;

      final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
        refreshCalls++;
        expect(options.path, equals(ApiEndpoints.authRefreshToken));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'data': {
              'accessToken': 'fresh_access_999',
              'deviceId': 'dev_rotated_1',
              'user': {
                '_id': 'u_1',
                'name': 'Appon Islam',
                'email': 'appon@example.com',
                'role': 'USER',
              },
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
            'set-cookie': ['refreshToken=fresh_refresh_999; HttpOnly'],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      dio.httpClientAdapter = _FakeHttpAdapter((options) async {
        final authHeader = options.headers['Authorization']?.toString();
        if (authHeader != 'Bearer fresh_access_999') {
          return ResponseBody.fromString(
            jsonEncode({'message': 'Authentication failed: Token expired'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString(
          jsonEncode({'success': true, 'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          dio: dio,
          refreshDioOverride: refreshDio,
          onTokensRefreshed: (token, _) => refreshedTokenCallback = token,
        ),
      );

      final responses = await Future.wait([
        dio.get(ApiEndpoints.authMe),
        dio.get(ApiEndpoints.authSessions),
      ]);

      expect(responses[0].statusCode, equals(200));
      expect(responses[1].statusCode, equals(200));
      expect(refreshCalls, equals(1));
      expect(refreshedTokenCallback, equals('fresh_access_999'));
      expect(await storage.getAccessToken(), equals('fresh_access_999'));
      expect(await storage.getRefreshToken(), equals('fresh_refresh_999'));
      expect(await storage.getDeviceId(), equals('dev_rotated_1'));
    });

    test('Clears tokens and triggers onSessionExpired when refresh fails',
        () async {
      final storage = SharedPrefsTokenStorage();
      await storage.saveTokens(
        accessToken: 'expired_access',
        refreshToken: 'invalid_refresh',
      );
      await storage.saveDeviceId('dev_1');

      String? expiredMsg;
      final refreshDio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'message': 'Refresh token has already been consumed or revoked.'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'https://example.com/'));
      dio.httpClientAdapter = _FakeHttpAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'message': 'Authentication failed: Token expired'}),
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      dio.interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          dio: dio,
          refreshDioOverride: refreshDio,
          onSessionExpired: (msg) => expiredMsg = msg,
        ),
      );

      await expectLater(
        () => dio.get(ApiEndpoints.authMe),
        throwsA(isA<DioException>()),
      );
      expect(expiredMsg, isNotNull);
      expect(await storage.getAccessToken(), isNull);
    });
  });

  group('SocketService session_revoked Matching Tests', () {
    test('Matches allDevices=true regardless of deviceId', () {
      const payload = SessionRevokedPayload(
        userId: 'u_1',
        allDevices: true,
        reason: 'ALL_SESSIONS_TERMINATED',
        message: 'All sessions revoked',
      );
      expect(SocketService.shouldHandleRevocation(payload, 'dev_abc'), isTrue);
    });

    test('Matches exact deviceId and ignores other devices', () {
      const payload = SessionRevokedPayload(
        userId: 'u_1',
        deviceId: 'dev_target',
        allDevices: false,
        reason: 'SESSION_TERMINATED',
        message: 'Device session revoked',
      );
      expect(
        SocketService.shouldHandleRevocation(payload, 'dev_target'),
        isTrue,
      );
      expect(
        SocketService.shouldHandleRevocation(payload, 'dev_other'),
        isFalse,
      );
    });
  });

  group('ActiveSessionsScreen UI Tests', () {
    testWidgets('Displays active sessions and highlights "This Device"',
        (tester) async {
      SharedPreferences.setMockInitialValues({'fbs_device_id': 'dev_current_1'});

      final mockRepo = _SessionMockAuthRepository(
        sessions: [
          DeviceSessionModel(
            deviceId: 'dev_other_2',
            userAgent: 'Mozilla/5.0 Chrome/120 Windows',
            ipAddress: '103.10.20.99',
            lastUsedAt: DateTime(2026, 12, 13, 18, 30),
            isTrusted: true,
            isCurrentDevice: false,
          ),
          DeviceSessionModel(
            deviceId: 'dev_current_1',
            userAgent: 'FindBookStay Mobile (Android)',
            ipAddress: '103.10.20.1',
            lastUsedAt: DateTime(2026, 12, 14, 16, 0),
            isTrusted: true,
            isCurrentDevice: true,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authRepositoryProvider.overrideWithValue(mockRepo)],
          child: MaterialApp(
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
              ...AppLocalizations.localizationsDelegates,
            ],
            home: const ActiveSessionsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Active Devices'), findsOneWidget);
      expect(find.text('This Device'), findsOneWidget);
      expect(find.text('FindBookStay Mobile (Android)'), findsNWidgets(2));
      expect(find.text('Chrome on Windows'), findsOneWidget);
      expect(find.text('Sign Out All Devices'), findsOneWidget);
    });
  });
}
