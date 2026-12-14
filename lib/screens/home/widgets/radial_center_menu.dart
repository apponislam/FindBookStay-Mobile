import 'dart:math' as math;

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Data definition for a single radial action item around the bottom-center `+` button.
class RadialMenuAction {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final int categoryIndex;

  const RadialMenuAction({
    required this.label,
    required this.icon,
    required this.gradientColors,
    required this.categoryIndex,
  });
}

/// Sculpted bottom navigation background with a concave cradle curve in the center
/// designed to nestle the elevated `+` radial trigger button.
class CurvedNotchedBarPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;

  CurvedNotchedBarPainter({
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    const notchRadius = 38.0;
    const shoulder = 18.0;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(cx - notchRadius - shoulder, 0)
      ..cubicTo(
        cx - notchRadius - 2,
        0,
        cx - notchRadius + 2,
        24,
        cx,
        24,
      )
      ..cubicTo(
        cx + notchRadius - 2,
        24,
        cx + notchRadius + 2,
        0,
        cx + notchRadius + shoulder,
        0,
      )
      ..lineTo(w, 0)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    // Subtle top shadow
    canvas.drawShadow(path, shadowColor, 14, true);

    // Fill bar surface
    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Top hairline border along the sculpted curve
    final borderPath = Path()
      ..moveTo(0, 0)
      ..lineTo(cx - notchRadius - shoulder, 0)
      ..cubicTo(
        cx - notchRadius - 2,
        0,
        cx - notchRadius + 2,
        24,
        cx,
        24,
      )
      ..cubicTo(
        cx + notchRadius - 2,
        24,
        cx + notchRadius + 2,
        0,
        cx + notchRadius + shoulder,
        0,
      )
      ..lineTo(w, 0);

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CurvedNotchedBarPainter oldDelegate) {
    return backgroundColor != oldDelegate.backgroundColor ||
        borderColor != oldDelegate.borderColor ||
        shadowColor != oldDelegate.shadowColor;
  }
}

/// Paints a subtle glowing semicircular orbital ring connecting the 4 radial items
/// around the center `+` button.
class RadialOrbitPainter extends CustomPainter {
  final double progress;
  final double radius;
  final Offset center;
  final Color ringColor;
  final Color glowColor;

  RadialOrbitPainter({
    required this.progress,
    required this.radius,
    required this.center,
    required this.ringColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01) return;

    final clamped = progress.clamp(0.0, 1.0);
    final currentRadius = radius * clamped;

    // Outer soft halo arc (160° -> 20° across the upper half)
    final rect = Rect.fromCircle(center: center, radius: currentRadius);
    const startAngle = -math.pi * 0.92; // ~ -165 deg (left side)
    const sweepAngle = math.pi * 0.84; // sweeps across top to right side

    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.22 * clamped)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);

    final arcPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.65 * clamped)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Subtle inner orbital ring
    final innerRect = Rect.fromCircle(center: center, radius: currentRadius * 0.56);
    final innerPaint = Paint()
      ..color = ringColor.withValues(alpha: 0.28 * clamped)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawArc(innerRect, startAngle, sweepAngle, false, innerPaint);
  }

  @override
  bool shouldRepaint(covariant RadialOrbitPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        radius != oldDelegate.radius ||
        center != oldDelegate.center ||
        ringColor != oldDelegate.ringColor;
  }
}

/// Unique bottom-center `+` orb button with 4 radial orbital items fanning around it.
class RadialCenterMenuOverlay extends StatelessWidget {
  final Animation<double> animation;
  final bool isOpen;
  final bool isDark;
  final double bottomSafePadding;
  final List<RadialMenuAction> actions;
  final VoidCallback onToggle;
  final VoidCallback onDismiss;
  final ValueChanged<RadialMenuAction> onActionTap;

  const RadialCenterMenuOverlay({
    super.key,
    required this.animation,
    required this.isOpen,
    required this.isDark,
    required this.bottomSafePadding,
    required this.actions,
    required this.onToggle,
    required this.onDismiss,
    required this.onActionTap,
  });

  // Angles in degrees measured counter-clockwise from positive X axis (right)
  static const List<double> _anglesDeg = [156.0, 112.0, 68.0, 24.0];

  @override
  Widget build(BuildContext context) {
    final fabCenterBottom = bottomSafePadding + 46.0;
    const fabSize = 58.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final availableHeight = constraints.maxHeight;
        final orbitRadius =
            math.min(126.0, math.max(96.0, availableWidth * 0.31));
        final orbitCenter = Offset(
          availableWidth / 2,
          availableHeight - fabCenterBottom,
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final t = animation.value.clamp(0.0, 1.0);
            final bool showRadial = t > 0.005;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Fullscreen Dim Scrim when menu is open
                if (showRadial)
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onDismiss,
                      child: Container(
                        color: Colors.black.withValues(
                          alpha: (isDark ? 0.62 : 0.45) * t,
                        ),
                      ),
                    ),
                  ),

                // 2. Orbital Halo Ring & 4 Staggered Radial Pods around the + Button
                if (showRadial)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: !isOpen,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Curved Orbital Arc
                          Positioned.fill(
                            child: IgnorePointer(
                              child: CustomPaint(
                                painter: RadialOrbitPainter(
                                  progress: Curves.easeOutCubic.transform(t),
                                  radius: orbitRadius,
                                  center: orbitCenter,
                                  ringColor: AppColors.accent,
                                  glowColor: isDark
                                      ? AppColors.accent
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),

                          // 4 Radial Items fanning in a circle around the + button
                          for (int i = 0; i < actions.length && i < 4; i++)
                            _buildRadialPod(
                              action: actions[i],
                              index: i,
                              t: t,
                              orbitRadius: orbitRadius,
                              orbitCenter: orbitCenter,
                            ),
                        ],
                      ),
                    ),
                  ),

                // 3. Elevated Center `+` Orb Button (always visible & interactive)
                Positioned(
                  left: (availableWidth - fabSize) / 2,
                  bottom: fabCenterBottom - (fabSize / 2),
                  width: fabSize,
                  height: fabSize,
                  child: _CenterOrbTrigger(
                    isOpen: isOpen,
                    isDark: isDark,
                    progress: t,
                    onTap: onToggle,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildRadialPod({
    required RadialMenuAction action,
    required int index,
    required double t,
    required double orbitRadius,
    required Offset orbitCenter,
  }) {
    // Staggered spring animation out from the center + button
    final start = index * 0.08;
    final end = (0.72 + index * 0.09).clamp(0.0, 1.0);
    final rawInterval = ((t - start) / (end - start)).clamp(0.0, 1.0);
    final curved = Curves.easeOutBack.transform(rawInterval);
    final opacity = Curves.easeOut.transform(rawInterval);

    final angleRad = _anglesDeg[index] * (math.pi / 180.0);
    final dx = math.cos(angleRad) * orbitRadius * curved;
    final dy = -math.sin(angleRad) * orbitRadius * curved;

    const podWidth = 76.0;
    const podHeight = 80.0;

    return Positioned(
      left: orbitCenter.dx + dx - (podWidth / 2),
      top: orbitCenter.dy + dy - 28.0,
      width: podWidth,
      height: podHeight,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: 0.35 + (0.65 * curved.clamp(0.0, 1.15)),
          child: GestureDetector(
            onTap: () => onActionTap(action),
            behavior: HitTestBehavior.opaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular Glowing Action Pod
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: action.gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: action.gradientColors.first.withValues(alpha: 0.42),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Icon(
                    action.icon,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                // Compact Floating Pill Label
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    action.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterOrbTrigger extends StatefulWidget {
  final bool isOpen;
  final bool isDark;
  final double progress;
  final VoidCallback onTap;

  const _CenterOrbTrigger({
    required this.isOpen,
    required this.isDark,
    required this.progress,
    required this.onTap,
  });

  @override
  State<_CenterOrbTrigger> createState() => _CenterOrbTriggerState();
}

class _CenterOrbTriggerState extends State<_CenterOrbTrigger> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final gradient = widget.isOpen
        ? const LinearGradient(
            colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : (widget.isDark
            ? const LinearGradient(
                colors: [AppColors.accent, Color(0xFF0D9488)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFF145345), AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ));

    return GestureDetector(
      key: const ValueKey('center_radial_menu_button'),
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: Semantics(
        button: true,
        label: 'Quick Explore Menu',
        child: AnimatedScale(
          scale: _isPressed ? 0.90 : (widget.isOpen ? 1.06 : 1.0),
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: Container(
            decoration: BoxDecoration(
              gradient: gradient,
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isOpen
                    ? Colors.white
                    : (widget.isDark ? Colors.white : AppColors.accent),
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (widget.isOpen
                          ? AppColors.error
                          : AppColors.accent)
                      .withValues(alpha: widget.isOpen ? 0.45 : 0.35),
                  blurRadius: widget.isOpen ? 20 : 14,
                  spreadRadius: widget.isOpen ? 2 : 0,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: Transform.rotate(
                angle: widget.progress * (math.pi / 4), // 45 deg: + -> ×
                child: Icon(
                  Icons.add_rounded,
                  size: 30,
                  color: widget.isOpen
                      ? Colors.white
                      : (widget.isDark ? AppColors.primaryDark : Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
