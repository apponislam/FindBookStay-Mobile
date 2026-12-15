import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_formatters.dart';
import '../../../features/listings/domain/explore_listing_item.dart';
import '../../../l10n/app_localizations.dart';

/// Formats an [ExploreListingItem] price with active locale BDT formatting and unit suffix.
String formatExplorePrice(
  ExploreListingItem item,
  AppLocalizations? l10n,
  String localeCode,
) {
  final formatted = AppFormatters.formatCurrency(
    item.price,
    locale: localeCode,
  );
  final unit = switch (item.priceUnit?.toUpperCase()) {
    'PER_MONTH' => l10n?.perMonthShort ?? '/mo',
    'PER_NIGHT' => l10n?.perNightShort ?? '/night',
    'PER_HOUR' => l10n?.perHourShort ?? '/hr',
    'PER_DAY' => '/day',
    'TOTAL' => ' ${l10n?.totalPriceTag ?? 'Total'}',
    _ => switch (item.type) {
        ExploreListingType.home => l10n?.perMonthShort ?? '/mo',
        ExploreListingType.stay => l10n?.perNightShort ?? '/night',
        ExploreListingType.turf => l10n?.perHourShort ?? '/hr',
        ExploreListingType.property => '',
      },
  };
  return '$formatted$unit';
}

/// Editorial horizontal spotlight card used in the Featured carousel on Home
/// with tactile hover zoom, press bounce, Material ink ripple, and crisp corners.
class FeaturedSpotCard extends StatefulWidget {
  final ExploreListingItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const FeaturedSpotCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  State<FeaturedSpotCard> createState() => _FeaturedSpotCardState();
}

class _FeaturedSpotCardState extends State<FeaturedSpotCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  static const double _radius = 22.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final priceLabel = formatExplorePrice(widget.item, l10n, localeCode);
    final bool isActive = _isHovered || _isPressed;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(12 * (1 - progress), 0),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : (_isHovered ? 1.015 : 1.0),
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 266,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              color: AppColors.primaryDark,
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? widget.item.accentColor.withValues(alpha: 0.30)
                      : Colors.black.withValues(alpha: 0.16),
                  blurRadius: isActive ? 20 : 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: _isHovered ? 1.06 : 1.0,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    child: _ListingImageBackdrop(item: widget.item),
                  ),

                  // Multi-stop editorial dark scrim for sharp white text legibility
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.18),
                          Colors.black.withValues(alpha: 0.08),
                          Colors.black.withValues(alpha: 0.88),
                        ],
                        stops: const [0.0, 0.40, 1.0],
                      ),
                    ),
                  ),

                  // Clean rim border overlay
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_radius),
                          border: Border.all(
                            color: isActive
                                ? widget.item.accentColor
                                    .withValues(alpha: 0.85)
                                : Colors.white.withValues(alpha: 0.16),
                            width: isActive ? 1.6 : 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Tap Ripple Layer behind Favorite button
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(_radius),
                        splashColor:
                            widget.item.accentColor.withValues(alpha: 0.25),
                        highlightColor: Colors.white.withValues(alpha: 0.10),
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

                  // Top row: Subtype pill + Favorite button
                  Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.56),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.20),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    widget.item.categoryIcon,
                                    size: 12,
                                    color: widget.item.accentColor,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      widget.item.subTypeLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _FavoriteCircleButton(
                          isFavorite: widget.isFavorite,
                          onTap: widget.onToggleFavorite,
                        ),
                      ],
                    ),
                  ),

                  // Bottom overlay content
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 13,
                    child: IgnorePointer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.item.isVerified ||
                              widget.item.rating != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  if (widget.item.isVerified)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.accent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        l10n?.verifiedBadge ?? 'Verified',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                    ),
                                  if (widget.item.rating != null &&
                                      widget.item.rating! > 0) ...[
                                    const Spacer(),
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: Color(0xFFFBBF24),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      widget.item.rating!.toStringAsFixed(1),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          Text(
                            widget.item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: Color(0xFFD1FAE5),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  widget.item.locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: Colors.white.withValues(alpha: 0.86),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.55),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: const Color(0xFF6EE7B7)
                                        .withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Text(
                                  priceLabel,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF6EE7B7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modern animated listing card displayed across the Home horizontal carousel
/// and Category vertical explorer feed.
class ExploreListingCard extends StatefulWidget {
  final ExploreListingItem item;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final double? width;
  final EdgeInsetsGeometry? margin;

  const ExploreListingCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
    this.width,
    this.margin,
  });

  @override
  State<ExploreListingCard> createState() => _ExploreListingCardState();
}

class _ExploreListingCardState extends State<ExploreListingCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  static const double _radius = 22.0;

  List<({IconData icon, String label})> _buildSpecs(String localeCode) {
    final specs = <({IconData icon, String label})>[];
    final item = widget.item;
    if (item.bedrooms != null && item.bedrooms! > 0) {
      specs.add((
        icon: Icons.bed_outlined,
        label: '${AppFormatters.formatNumber(item.bedrooms!, locale: localeCode)} Beds',
      ));
    }
    if (item.bathrooms != null && item.bathrooms! > 0) {
      specs.add((
        icon: Icons.bathtub_outlined,
        label: '${AppFormatters.formatNumber(item.bathrooms!, locale: localeCode)} Baths',
      ));
    }
    if (item.sizeSqFt != null && item.sizeSqFt! > 0) {
      specs.add((
        icon: Icons.square_foot_rounded,
        label: '${AppFormatters.formatNumber(item.sizeSqFt!, locale: localeCode)} sqft',
      ));
    }
    if (item.maxGuests != null && item.maxGuests! > 0) {
      specs.add((
        icon: Icons.group_outlined,
        label: 'Max ${AppFormatters.formatNumber(item.maxGuests!, locale: localeCode)}',
      ));
    }
    if (item.bedCount != null && item.bedCount! > 0) {
      specs.add((
        icon: Icons.bed_outlined,
        label: '${AppFormatters.formatNumber(item.bedCount!, locale: localeCode)} Beds',
      ));
    }
    if (item.slotDurationMinutes != null && item.slotDurationMinutes! > 0) {
      specs.add((
        icon: Icons.schedule_rounded,
        label: '${item.slotDurationMinutes}m slot',
      ));
    }
    if (item.hasFloodlights == true) {
      specs.add((
        icon: Icons.wb_incandescent_outlined,
        label: 'Floodlights',
      ));
    }
    return specs.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final localeCode = Localizations.localeOf(context).languageCode;
    final cardColor = isDark ? AppColors.darkCard : Colors.white;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final item = widget.item;
    final priceText = formatExplorePrice(item, l10n, localeCode);
    final specs = _buildSpecs(localeCode);
    final bool isActive = _isHovered || _isPressed;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) {
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - progress)),
            child: child,
          ),
        );
      },
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _isPressed ? 0.975 : (_isHovered ? 1.01 : 1.0),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.width,
            margin: widget.margin ?? const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(_radius),
              boxShadow: [
                BoxShadow(
                  color: isActive
                      ? item.accentColor.withValues(alpha: 0.22)
                      : (isDark
                          ? Colors.black.withValues(alpha: 0.30)
                          : AppColors.primary.withValues(alpha: 0.06)),
                  blurRadius: isActive ? 20 : 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_radius),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Hero Cover Photo
                      SizedBox(
                        height: 170,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AnimatedScale(
                              scale: _isHovered ? 1.06 : 1.0,
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              child: _ListingImageBackdrop(item: item),
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.14),
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.60),
                                  ],
                                  stops: const [0.0, 0.48, 1.0],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 12,
                              left: 12,
                              right: 12,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black
                                                .withValues(alpha: 0.56),
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.16),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                item.categoryIcon,
                                                size: 13,
                                                color: item.accentColor,
                                              ),
                                              const SizedBox(width: 5),
                                              Flexible(
                                                child: Text(
                                                  item.subTypeLabel,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (item.isVerified)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 5,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.accent,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.verified_rounded,
                                                  size: 12,
                                                  color: AppColors.primaryDark,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  l10n?.verifiedBadge ??
                                                      'Verified',
                                                  style: GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w800,
                                                    color:
                                                        AppColors.primaryDark,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 44),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.primaryDark
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.18),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  priceText,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.accent
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                            if (item.rating != null && item.rating! > 0)
                              Positioned(
                                right: 12,
                                bottom: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.60),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 13,
                                        color: Color(0xFFFBBF24),
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        item.rating!.toStringAsFixed(1),
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Card Details Body
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                                height: 1.24,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  size: 14,
                                  color: isDark
                                      ? AppColors.accent
                                      : AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    item.locationLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (specs.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (int i = 0; i < specs.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 7),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkSurface
                                              : AppColors.background,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border:
                                              Border.all(color: borderColor),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              specs[i].icon,
                                              size: 12.5,
                                              color: isDark
                                                  ? AppColors.accent
                                                  : AppColors.primary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              specs[i].label,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Crisp Rim Border Overlay
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(_radius),
                          border: Border.all(
                            color: isActive
                                ? item.accentColor.withValues(alpha: 0.75)
                                : borderColor,
                            width: isActive ? 1.5 : 1.0,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Card Tap Overlay (leaving favorite button interactive above via Positioned)
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(_radius),
                        splashColor: item.accentColor.withValues(alpha: 0.14),
                        highlightColor: Colors.transparent,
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

                  // Keep top-right favorite button clickable above InkWell
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _FavoriteCircleButton(
                      isFavorite: widget.isFavorite,
                      onTap: widget.onToggleFavorite,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive Quick-View modal bottom sheet when tapping any listing card.
void showListingQuickViewSheet(
  BuildContext context, {
  required ExploreListingItem item,
  required bool isFavorite,
  required VoidCallback onToggleFavorite,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      final l10n = AppLocalizations.of(ctx);
      final localeCode = Localizations.localeOf(ctx).languageCode;
      final surface = isDark ? AppColors.darkCard : Colors.white;
      final textPrimary =
          isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
      final textSecondary =
          isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
      final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

      return DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (_, scrollController) {
          return Container(
            decoration: BoxDecoration(
              color: surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 200,
                          width: double.infinity,
                          child: _ListingImageBackdrop(item: item),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: item.accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              item.subTypeLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: item.accentColor,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatExplorePrice(item, l10n, localeCode),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color:
                                  isDark ? AppColors.accent : AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 16,
                            color:
                                isDark ? AppColors.accent : AppColors.primary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              item.address.isNotEmpty
                                  ? '${item.address}, ${item.locationLabel}'
                                  : item.locationLabel,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (item.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          l10n?.quickViewDescription ?? 'About this space',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            color: textSecondary,
                            height: 1.45,
                          ),
                        ),
                      ],
                      if (item.amenities.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(
                          l10n?.quickViewAmenities ?? 'Amenities',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: item.amenities.map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkSurface
                                    : AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: borderColor),
                              ),
                              child: Text(
                                tag,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: textPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (item.contactPhone != null &&
                          item.contactPhone!.trim().isNotEmpty)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: item.contactPhone!),
                              );
                              Navigator.of(ctx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: AppColors.primary,
                                  behavior: SnackBarBehavior.floating,
                                  content: Text(
                                    '${item.contactPhone} copied',
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.phone_rounded, size: 18),
                            label: Text(
                              '${l10n?.quickViewCallOwner ?? 'Call Owner'} · ${item.contactPhone}',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? AppColors.accent : AppColors.primary,
                              foregroundColor: isDark
                                  ? AppColors.primaryDark
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _FavoriteCircleButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _FavoriteCircleButton({
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: AnimatedScale(
        scale: isFavorite ? 1.12 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.48),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: 17,
            color: isFavorite ? const Color(0xFFF43F5E) : Colors.white,
          ),
        ),
      ),
    );
  }
}

class _ListingImageBackdrop extends StatelessWidget {
  final ExploreListingItem item;

  const _ListingImageBackdrop({required this.item});

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            item.accentColor.withValues(alpha: 0.28),
            AppColors.primaryDark,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          item.categoryIcon,
          size: 46,
          color: Colors.white.withValues(alpha: 0.45),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (item.featuredImageUrl.isEmpty) {
      return _placeholder();
    }
    return Image.network(
      item.featuredImageUrl,
      fit: BoxFit.cover,
      cacheWidth: 640,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }
}
