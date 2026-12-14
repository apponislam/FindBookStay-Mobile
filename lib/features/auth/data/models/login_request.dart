/// Data payload for logging in a user.
class LoginRequest {
  final String email;
  final String password;
  final String? fcmToken;
  final String? deviceId;

  const LoginRequest({
    required this.email,
    required this.password,
    this.fcmToken,
    this.deviceId,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'email': email.trim(),
      'password': password,
    };
    if (fcmToken != null && fcmToken!.trim().isNotEmpty) {
      map['fcmToken'] = fcmToken!.trim();
    }
    if (deviceId != null && deviceId!.trim().isNotEmpty) {
      map['deviceId'] = deviceId!.trim();
    }
    return map;
  }
}
