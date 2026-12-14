/// Represents an active device login session returned by `GET /api/v1/auth/sessions`.
class DeviceSessionModel {
  final String deviceId;
  final String userAgent;
  final String ipAddress;
  final DateTime? lastUsedAt;
  final bool isTrusted;
  final bool isCurrentDevice;

  const DeviceSessionModel({
    required this.deviceId,
    required this.userAgent,
    required this.ipAddress,
    this.lastUsedAt,
    this.isTrusted = true,
    this.isCurrentDevice = false,
  });

  factory DeviceSessionModel.fromJson(Map<String, dynamic> json) {
    final rawLastUsed = json['lastUsedAt']?.toString();
    return DeviceSessionModel(
      deviceId: json['deviceId']?.toString() ?? '',
      userAgent: json['userAgent']?.toString() ?? 'Unknown Device',
      ipAddress: json['ipAddress']?.toString() ?? 'Unknown IP',
      lastUsedAt: rawLastUsed != null ? DateTime.tryParse(rawLastUsed) : null,
      isTrusted: json['isTrusted'] as bool? ?? true,
      isCurrentDevice: json['isCurrentDevice'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'userAgent': userAgent,
      'ipAddress': ipAddress,
      if (lastUsedAt != null) 'lastUsedAt': lastUsedAt!.toIso8601String(),
      'isTrusted': isTrusted,
      'isCurrentDevice': isCurrentDevice,
    };
  }

  /// Whether the session originated from a mobile device or Flutter mobile client.
  bool get isMobile {
    final ua = userAgent.toLowerCase();
    return ua.contains('android') ||
        ua.contains('iphone') ||
        ua.contains('ipad') ||
        ua.contains('ios') ||
        ua.contains('mobile') ||
        ua.contains('dart') ||
        ua.contains('flutter');
  }

  /// Clean, human-readable device title derived from [userAgent].
  String get displayName {
    final ua = userAgent.trim();
    if (ua.isEmpty || ua.toLowerCase() == 'unknown') {
      return 'Unknown Device';
    }

    final lower = ua.toLowerCase();
    if (lower.contains('findbookstay')) return ua;
    if (lower.contains('dart')) return 'FindBookStay Mobile App';

    String browser = '';
    if (lower.contains('edg/') || lower.contains('edge')) {
      browser = 'Edge';
    } else if (lower.contains('chrome/') && !lower.contains('edg')) {
      browser = 'Chrome';
    } else if (lower.contains('firefox/')) {
      browser = 'Firefox';
    } else if (lower.contains('safari/') && !lower.contains('chrome')) {
      browser = 'Safari';
    }

    String os = '';
    if (lower.contains('android')) {
      os = 'Android';
    } else if (lower.contains('iphone')) {
      os = 'iPhone';
    } else if (lower.contains('ipad')) {
      os = 'iPad';
    } else if (lower.contains('windows')) {
      os = 'Windows';
    } else if (lower.contains('macintosh') || lower.contains('mac os')) {
      os = 'macOS';
    } else if (lower.contains('linux')) {
      os = 'Linux';
    }

    if (browser.isNotEmpty && os.isNotEmpty) return '$browser on $os';
    if (os.isNotEmpty) return os;
    if (browser.isNotEmpty) return browser;
    return ua;
  }
}
