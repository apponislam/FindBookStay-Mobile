import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Interactive category launcher card with smooth one-shot entrance motion,
/// hover zoom/glow, tactile press bounce, Material ink ripple, and rich backdrop.
class CategoryShowcaseCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? imageAsset;
  final List<Color> gradient;
  final int index;
  final VoidCallback onTap;

  const CategoryShowcaseCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imageAsset,
    required this.gradient,
    this.index = 0,
    required this.onTap,
  });

  @override
  State<CategoryShowcaseCard> createState() => _CategoryShowcaseCardState();
}

class _CategoryShowcaseCardState extends State<CategoryShowcaseCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final delayMs = widget.index * 55;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 320 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - progress)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 136,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: (_isHovered || _isPressed)
                    ? widget.gradient.first
                    : (isDark
                        ? AppColors.darkBorder
                        : Colors.white.withValues(alpha: 0.85)),
                width: (_isHovered || _isPressed) ? 1.8 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: (_isHovered || _isPressed)
                      ? widget.gradient.first.withValues(alpha: 0.34)
                      : Colors.black.withValues(alpha: isDark ? 0.32 : 0.12),
                  blurRadius: (_isHovered || _isPressed) ? 18 : 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Backdrop Image with subtle zoom on hover
                AnimatedScale(
                  scale: _isHovered ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  child: widget.imageAsset != null
                      ? Image.asset(
                          widget.imageAsset!,
                          fit: BoxFit.cover,
                          cacheWidth: 480,
                          errorBuilder: (_, _, _) =>
                              _ArchitecturalCategoryBackdrop(
                            gradient: widget.gradient,
                          ),
                        )
                      : _ArchitecturalCategoryBackdrop(
                          gradient: widget.gradient,
                        ),
                ),

                // Subtle top-left glass sheen highlight
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(
                            alpha: _isHovered ? 0.18 : 0.08,
                          ),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5],
                      ),
                    ),
                  ),
                ),

                // Deep editorial contrast scrim
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.10),
                          Colors.black.withValues(alpha: 0.22),
                          Colors.black.withValues(alpha: 0.86),
                        ],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),
                ),

                // Top Row: Gradient Icon Pill + Animated Forward Arrow
                Positioned(
                  top: 11,
                  left: 11,
                  right: 11,
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: widget.gradient,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  widget.gradient.first.withValues(alpha: 0.45),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child:
                            Icon(widget.icon, color: Colors.white, size: 18),
                      ),
                      const Spacer(),
                      AnimatedSlide(
                        offset: _isHovered
                            ? const Offset(0.14, 0)
                            : Offset.zero,
                        duration: const Duration(milliseconds: 180),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.42),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.26),
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Title & Subtitle
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withValues(alpha: 0.86),
                        ),
                      ),
                    ],
                  ),
                ),

                // Full-Card Material InkWell for Crisp Tap Ripple Feedback
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      splashColor: widget.gradient.first.withValues(alpha: 0.28),
                      highlightColor: Colors.white.withValues(alpha: 0.12),
                      onTapDown: (_) => setState(() => _isPressed = true),
                      onTapCancel: () => setState(() => _isPressed = false),
                      onTap: () {
                        setState(() => _isPressed = false);
                        HapticFeedback.selectionClick();
                        widget.onTap();
                      },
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

class _ArchitecturalCategoryBackdrop extends StatelessWidget {
  final List<Color> gradient;

  const _ArchitecturalCategoryBackdrop({required this.gradient});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SkylineBackdropPainter(accentColor: gradient.first),
    );
  }
}

class _SkylineBackdropPainter extends CustomPainter {
  final Color accentColor;

  _SkylineBackdropPainter({required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A2A4A),
          Color(0xFF0E4A6F),
          Color(0xFF06241B),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // Dusk architectural horizon glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: 0.45),
          const Color(0xFFFDE68A).withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(w * 0.72, h * 0.28),
          radius: w * 0.55,
        ),
      );
    canvas.drawCircle(Offset(w * 0.72, h * 0.28), w * 0.55, glowPaint);

    // Sleek modern residential towers
    final b1 = Paint()..color = const Color(0xFF0E344E);
    final b2 = Paint()..color = const Color(0xFF144B6E);
    final b3 = Paint()..color = const Color(0xFF0B293D);

    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.34, w * 0.26, h * 0.66), b1);
    canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.16, w * 0.30, h * 0.84), b2);
    canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.38, w * 0.24, h * 0.62), b3);

    // Warm lit architectural glass windows
    final windowPaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.78);
    for (int row = 0; row < 5; row++) {
      for (int col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              w * 0.40 + col * 14.0,
              h * 0.24 + row * 14.0,
              8.5,
              6.5,
            ),
            const Radius.circular(1.5),
          ),
          windowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkylineBackdropPainter oldDelegate) =>
      accentColor != oldDelegate.accentColor;
}
