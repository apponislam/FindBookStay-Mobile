import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/errors/app_exception.dart';
import '../../core/storage/token_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/app_formatters.dart';
import '../../features/auth/data/models/device_session_model.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../l10n/app_localizations.dart';

/// Account Security / Active Devices Screen:
/// - `GET /api/v1/auth/sessions` -> lists active devices and highlights `isCurrentDevice`
/// - `DELETE /api/v1/auth/sessions/:deviceId` -> revokes a single device (signs out locally if current)
/// - `POST /api/v1/auth/sessions/terminate-all` -> revokes all sessions and signs out locally
class ActiveSessionsScreen extends ConsumerStatefulWidget {
  const ActiveSessionsScreen({super.key});

  @override
  ConsumerState<ActiveSessionsScreen> createState() =>
      _ActiveSessionsScreenState();
}

class _ActiveSessionsScreenState extends ConsumerState<ActiveSessionsScreen> {
  List<DeviceSessionModel> _sessions = const [];
  String? _localDeviceId;
  bool _isLoading = true;
  String? _errorMessage;
  String? _revokingDeviceId;
  bool _isTerminatingAll = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadSessions);
  }

  Future<void> _loadSessions() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final localDeviceId = await ref.read(tokenStorageProvider).getDeviceId();
      final sessions =
          await ref.read(authControllerProvider.notifier).getActiveSessions();

      // Sort current device first, then newest lastUsedAt first
      final sorted = [...sessions]..sort((a, b) {
          final aCurrent = _isSessionCurrent(a, localDeviceId);
          final bCurrent = _isSessionCurrent(b, localDeviceId);
          if (aCurrent != bCurrent) return aCurrent ? -1 : 1;
          final aTime = a.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bTime = b.lastUsedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
        });

      if (!mounted) return;
      setState(() {
        _localDeviceId = localDeviceId;
        _sessions = sorted;
        _isLoading = false;
      });
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.userMessage;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load active device sessions.';
        _isLoading = false;
      });
    }
  }

  bool _isSessionCurrent(DeviceSessionModel session, String? localDeviceId) {
    if (session.isCurrentDevice) return true;
    return localDeviceId != null &&
        localDeviceId.isNotEmpty &&
        session.deviceId == localDeviceId;
  }

  Future<void> _confirmAndRevokeSession(DeviceSessionModel session) async {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCurrent = _isSessionCurrent(session, _localDeviceId);

    HapticFeedback.mediumImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n?.revokeSessionConfirmTitle ?? 'Revoke Device Session?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: Text(
          isCurrent
              ? (l10n?.revokeCurrentDeviceConfirmMessage ??
                  'This is your current device. Revoking it will immediately sign you out.')
              : (l10n?.revokeSessionConfirmMessage ??
                  'This device will be immediately signed out and will need to sign in again.'),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l10n?.cancel ?? 'Cancel',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n?.revokeSession ?? 'Revoke',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _revokingDeviceId = session.deviceId);
    try {
      await ref.read(authControllerProvider.notifier).terminateSession(
            session.deviceId,
            isCurrentDevice: isCurrent,
          );

      if (!mounted) return;
      if (!isCurrent) {
        setState(() {
          _sessions = _sessions
              .where((s) => s.deviceId != session.deviceId)
              .toList();
          _revokingDeviceId = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Text(
              l10n?.sessionRevokedSuccess ??
                  'Device session revoked successfully.',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      }
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _revokingDeviceId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(e.userMessage),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _revokingDeviceId = null);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text('Failed to revoke device session.'),
        ),
      );
    }
  }

  Future<void> _confirmAndTerminateAll() async {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    HapticFeedback.heavyImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n?.terminateAllConfirmTitle ?? 'Sign Out All Devices?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: Text(
          l10n?.terminateAllConfirmMessage ??
              'All active sessions across every device (including this one) will be terminated immediately.',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l10n?.cancel ?? 'Cancel',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n?.terminateAllSessions ?? 'Sign Out All Devices',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isTerminatingAll = true);
    try {
      await ref.read(authControllerProvider.notifier).terminateAllSessions();
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _isTerminatingAll = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(e.userMessage),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isTerminatingAll = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text('Failed to terminate all sessions.'),
        ),
      );
    }
  }

  String _formatLastUsed(DateTime? dt, String locale) {
    if (dt == null) return '-';
    final local = dt.toLocal();
    final date = AppFormatters.formatDate(local, locale: locale);
    final time = AppFormatters.formatTime(local, locale: locale);
    return '$date · $time';
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final l10n = AppLocalizations.of(context);
    final locale = l10n?.localeName ?? 'en';

    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          splashRadius: 22,
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.activeDevicesTitle ?? 'Active Devices',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
        actions: [
          IconButton(
            splashRadius: 22,
            tooltip: l10n?.retry ?? 'Refresh',
            onPressed: _isLoading ? null : _loadSessions,
            icon: Icon(
              Icons.refresh_rounded,
              color: isDark ? AppColors.accent : AppColors.primary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? AppColors.accent : AppColors.primary,
                  ),
                ),
              )
            : _errorMessage != null
                ? _buildErrorState(isDark: isDark, l10n: l10n)
                : RefreshIndicator(
                    onRefresh: _loadSessions,
                    color: isDark ? AppColors.accent : AppColors.primary,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      children: [
                        // Security Banner
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkCard
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkAccentLight
                                      : AppColors.accentLight,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  Icons.security_rounded,
                                  size: 22,
                                  color: isDark
                                      ? AppColors.accent
                                      : AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.darkAccentLight
                                            : AppColors.accentLight,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        l10n?.activeSessionsCount(
                                                _sessions.length) ??
                                            '${_sessions.length} Active Session(s)',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppColors.accent
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      l10n?.activeDevicesHeaderDesc ??
                                          'Devices currently signed in to your FindBookStay account. Revoke any session you don\'t recognize.',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        color: secondaryColor,
                                        height: 1.45,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (_sessions.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 48,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isDark
                                    ? AppColors.darkBorder
                                    : AppColors.border,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.devices_other_rounded,
                                  size: 40,
                                  color: secondaryColor,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  l10n?.noActiveSessions ??
                                      'No active sessions found',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ..._sessions.map((session) {
                            final isCurrent =
                                _isSessionCurrent(session, _localDeviceId);
                            return _buildSessionCard(
                              session: session,
                              isCurrent: isCurrent,
                              isDark: isDark,
                              locale: locale,
                              l10n: l10n,
                            );
                          }),

                        if (_sessions.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: OutlinedButton.icon(
                              onPressed: _isTerminatingAll
                                  ? null
                                  : _confirmAndTerminateAll,
                              icon: _isTerminatingAll
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                          AppColors.error,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.logout_rounded,
                                      size: 18,
                                      color: AppColors.error,
                                    ),
                              label: Text(
                                l10n?.terminateAllSessions ??
                                    'Sign Out All Devices',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.error,
                                  width: 1.3,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildSessionCard({
    required DeviceSessionModel session,
    required bool isCurrent,
    required bool isDark,
    required String locale,
    required AppLocalizations? l10n,
  }) {
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final isRevoking = _revokingDeviceId == session.deviceId;
    final formattedTime = _formatLastUsed(session.lastUsedAt, locale);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrent
            ? (isDark ? const Color(0xFF132F28) : AppColors.accentLight)
            : (isDark ? AppColors.darkCard : AppColors.surface),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCurrent
              ? AppColors.accent
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: isCurrent ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                ),
                child: Icon(
                  session.isMobile
                      ? Icons.smartphone_rounded
                      : Icons.laptop_mac_rounded,
                  size: 22,
                  color: isCurrent
                      ? AppColors.accent
                      : (isDark ? AppColors.accent : AppColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          session.displayName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              l10n?.thisDevice ?? 'This Device',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        if (session.isTrusted && !isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              l10n?.trustedDevice ?? 'Trusted',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isDark
                                    ? AppColors.accent
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      session.userAgent,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: (isDark ? AppColors.darkBorder : AppColors.border)
                .withValues(alpha: 0.7),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.public_rounded,
                          size: 13.5,
                          color: secondaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          session.ipAddress,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.5,
                          color: secondaryColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n?.lastActiveAt(formattedTime) ??
                                'Last active: $formattedTime',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: secondaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: isRevoking || _isTerminatingAll
                    ? null
                    : () => _confirmAndRevokeSession(session),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.error,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  backgroundColor: AppColors.error.withValues(alpha: 0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isRevoking
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.error),
                        ),
                      )
                    : Text(
                        l10n?.revokeSession ?? 'Revoke',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.error,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState({
    required bool isDark,
    required AppLocalizations? l10n,
  }) {
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: AppColors.error,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Something went wrong',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadSessions,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(
                l10n?.retry ?? 'Retry',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? AppColors.accent : AppColors.primary,
                foregroundColor: isDark ? AppColors.primaryDark : Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n?.activeDevicesTitle ?? 'Active Devices',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
