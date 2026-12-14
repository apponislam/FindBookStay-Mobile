import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../features/auth/presentation/providers/auth_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/sign_in_screen.dart';
import '../../listings/create_home_screen.dart';
import '../../listings/create_property_screen.dart';
import '../../listings/create_stay_screen.dart';
import '../../listings/create_turf_screen.dart';
import '../providers/home_providers.dart';
import '../widgets/explore_listing_card.dart';
import 'inbox_tab.dart';

/// Redesigned Home / Explore Screen:
/// Features an emerald hero header with floating live search & city filter,
/// 4-category Bento quick hub, popular destination strip, Featured Spotlight carousel,
/// live filtered feed across Rent / Stays / Turfs / Buy, and Host quick CTA.
class ExploreTab extends ConsumerStatefulWidget {
  const ExploreTab({super.key});

  @override
  ConsumerState<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends ConsumerState<ExploreTab> {
  final TextEditingController _searchController = TextEditingController();

  static const List<String> _popularAreas = [
    'Banani',
    'Gulshan',
    'Dhanmondi',
    'Bashundhara',
    'Uttara',
    "Cox's Bazar",
    'Sylhet',
  ];

  static const List<String> _cities = [
    'Dhaka',
    'Chattogram',
    "Cox's Bazar",
    'Sylhet',
    'Rajshahi',
    'Khulna',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getCategories(AppLocalizations? l10n) => [
        {
          'title': l10n?.categoryAllSpaces ?? 'All Spaces',
          'icon': Icons.grid_view_rounded,
        },
        {
          'title': l10n?.categoryRentFlats ?? 'Rent Flats',
          'icon': Icons.home_work_rounded,
        },
        {
          'title': l10n?.categoryHotelStays ?? 'Hotel Stays',
          'icon': Icons.hotel_rounded,
        },
        {
          'title': l10n?.categorySportsTurfs ?? 'Sports Turfs',
          'icon': Icons.sports_soccer_rounded,
        },
        {
          'title': l10n?.categoryBuyProperty ?? 'Buy Property',
          'icon': Icons.real_estate_agent_rounded,
        },
      ];

  void _openCitySelector() {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentCity = ref.read(exploreFeedProvider).selectedCity;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n?.selectCityTitle ?? 'Select City',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _CityOptionChip(
                  label: l10n?.allCities ?? 'All Cities',
                  isSelected: currentCity == null,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    ref.read(exploreFeedProvider.notifier).setCity(null);
                  },
                ),
                ..._cities.map(
                  (city) => _CityOptionChip(
                    label: city,
                    isSelected: currentCity == city,
                    onTap: () {
                      Navigator.of(ctx).pop();
                      ref.read(exploreFeedProvider.notifier).setCity(city);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openFilterAndSortSheet() {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.read(exploreFeedProvider);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n?.sortByTitle ?? 'Sort Listings',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _searchController.clear();
                    ref.read(exploreFeedProvider.notifier).clearFilters();
                  },
                  child: Text(
                    l10n?.clearFilters ?? 'Clear Filters',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _SortOptionTile(
              title: l10n?.sortNewest ?? 'Newest First',
              icon: Icons.schedule_rounded,
              isSelected: feedState.sortOption == ExploreSortOption.newest,
              onTap: () {
                ref
                    .read(exploreFeedProvider.notifier)
                    .setSortOption(ExploreSortOption.newest);
                Navigator.of(ctx).pop();
              },
            ),
            _SortOptionTile(
              title: l10n?.sortPriceLow ?? 'Price: Low to High',
              icon: Icons.arrow_upward_rounded,
              isSelected: feedState.sortOption == ExploreSortOption.priceLow,
              onTap: () {
                ref
                    .read(exploreFeedProvider.notifier)
                    .setSortOption(ExploreSortOption.priceLow);
                Navigator.of(ctx).pop();
              },
            ),
            _SortOptionTile(
              title: l10n?.sortPriceHigh ?? 'Price: High to Low',
              icon: Icons.arrow_downward_rounded,
              isSelected: feedState.sortOption == ExploreSortOption.priceHigh,
              onTap: () {
                ref
                    .read(exploreFeedProvider.notifier)
                    .setSortOption(ExploreSortOption.priceHigh);
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateListingPicker({required bool isLoggedIn}) {
    if (!isLoggedIn) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.signInToCreateListing ??
                'Please sign in to publish a listing.',
          ),
        ),
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      );
      return;
    }

    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final options = [
      (
        title: l10n?.categoryRentFlats ?? 'Rent Flats',
        subtitle: l10n?.catSubRent ?? 'Flats & Seats',
        icon: Icons.home_work_rounded,
        colors: const [Color(0xFF10B981), Color(0xFF047857)],
        screenBuilder: () => const CreateHomeScreen(),
      ),
      (
        title: l10n?.categoryHotelStays ?? 'Hotel Stays',
        subtitle: l10n?.catSubStay ?? 'Hotels & Resorts',
        icon: Icons.hotel_rounded,
        colors: const [Color(0xFFF59E0B), Color(0xFFD97706)],
        screenBuilder: () => const CreateStayScreen(),
      ),
      (
        title: l10n?.categorySportsTurfs ?? 'Sports Turfs',
        subtitle: l10n?.catSubTurf ?? 'Hourly Pitches',
        icon: Icons.sports_soccer_rounded,
        colors: const [Color(0xFF14B8A6), Color(0xFF0F766E)],
        screenBuilder: () => const CreateTurfScreen(),
      ),
      (
        title: l10n?.categoryBuyProperty ?? 'Buy Property',
        subtitle: l10n?.catSubBuy ?? 'Verified Deeds',
        icon: Icons.real_estate_agent_rounded,
        colors: const [Color(0xFF38BDF8), Color(0xFF0284C7)],
        screenBuilder: () => const CreatePropertyScreen(),
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n?.chooseListingTypeTitle ?? 'What would you like to list?',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n?.chooseListingTypeSubtitle ??
                      'Select a category to open its publishing form',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                for (final opt in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: isDark
                          ? AppColors.darkSurface
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(ctx).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => opt.screenBuilder(),
                            ),
                          );
                        },
                        leading: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: opt.colors,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(opt.icon, color: Colors.white, size: 21),
                        ),
                        title: Text(
                          opt.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          opt.subtitle,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 15,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.textSecondary,
                        ),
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

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    final selectedCategoryIndex = ref.watch(selectedExploreCategoryProvider);
    final feedState = ref.watch(exploreFeedProvider);
    final riverpodUser = ref.watch(currentUserProvider);
    final riverpodAuth = ref.watch(isAuthenticatedProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final categories = _getCategories(l10n);

    return ListenableBuilder(
      listenable: AuthService.instance,
      builder: (context, _) {
        final isLoggedIn = riverpodAuth || AuthService.instance.isLoggedIn;
        final rawName = AuthService.instance.shortDisplayName.isNotEmpty
            ? AuthService.instance.shortDisplayName
            : (riverpodUser?.name ?? '');
        final displayName = rawName.trim().isNotEmpty ? rawName.trim() : 'Guest';

        return Scaffold(
          backgroundColor:
              isDark ? AppColors.darkBackground : AppColors.background,
          body: RefreshIndicator(
            color: AppColors.accent,
            onRefresh: () => ref.read(exploreFeedProvider.notifier).loadFeed(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // ── 1. Emerald Editorial Hero Header + Overlapping Search ────
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          MediaQuery.of(context).padding.top + 12,
                          20,
                          46,
                        ),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF0A241B),
                                    Color(0xFF071712),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFF06241B),
                                    Color(0xFF0E4738),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(30),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Action Bar
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    'assets/images/icon.png',
                                    width: 32,
                                    height: 32,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.holiday_village_rounded,
                                        color: AppColors.primaryDark,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Flexible(
                                  child: GestureDetector(
                                    onTap: _openCitySelector,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.location_on_rounded,
                                            size: 13,
                                            color: AppColors.accent,
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              feedState.selectedCity ??
                                                  (l10n?.allCities ??
                                                      'All Cities'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style:
                                                  GoogleFonts.plusJakartaSans(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          const Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 15,
                                            color: Colors.white70,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Inbox Icon (preserving Tooltip 'Inbox')
                                Tooltip(
                                  message: l10n?.navInbox ?? 'Inbox',
                                  child: GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const InboxTab(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.10),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.16),
                                        ),
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        alignment: Alignment.center,
                                        children: [
                                          const Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 17,
                                            color: Colors.white,
                                          ),
                                          if (isLoggedIn)
                                            Positioned(
                                              top: 6,
                                              right: 7,
                                              child: Container(
                                                width: 7,
                                                height: 7,
                                                decoration:
                                                    const BoxDecoration(
                                                  color: AppColors.accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    if (!isLoggedIn) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => const SignInScreen(),
                                        ),
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 11,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isLoggedIn
                                          ? AppColors.accent
                                              .withValues(alpha: 0.18)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isLoggedIn
                                            ? AppColors.accent
                                                .withValues(alpha: 0.45)
                                            : Colors.white,
                                      ),
                                    ),
                                    child: Text(
                                      isLoggedIn
                                          ? (l10n?.userGreeting(displayName) ??
                                              'Hi, $displayName')
                                          : (l10n?.signIn ?? 'Sign In'),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: isLoggedIn
                                            ? AppColors.accent
                                            : AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Hero Headline
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFA7F3D0),
                                  letterSpacing: 0.3,
                                ),
                                children: [
                                  const TextSpan(text: 'FindBookStay'),
                                  TextSpan(
                                    text:
                                        ' · ${l10n?.badgeDirect ?? '100% DIRECT'}',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n?.homeHeroSubtitle ?? 'Find your next space',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Overlapping Floating Search Bar
                      Positioned(
                        left: 20,
                        right: 20,
                        bottom: -26,
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.only(left: 14, right: 8),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.38 : 0.10,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                size: 22,
                                color: isDark
                                    ? AppColors.accent
                                    : AppColors.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  textInputAction: TextInputAction.search,
                                  onSubmitted: (value) => ref
                                      .read(exploreFeedProvider.notifier)
                                      .setSearchQuery(value),
                                  onChanged: (value) => setState(() {}),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: l10n?.homeSearchHint ??
                                        'Search area, flat, resort or turf...',
                                    hintStyle: GoogleFonts.plusJakartaSans(
                                      fontSize: 13,
                                      color: isDark
                                          ? AppColors.darkTextMuted
                                          : AppColors.textMuted,
                                    ),
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                              if (_searchController.text.isNotEmpty)
                                IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                    ref
                                        .read(exploreFeedProvider.notifier)
                                        .setSearchQuery('');
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              GestureDetector(
                                onTap: _openFilterAndSortSheet,
                                child: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.accent
                                        : AppColors.primary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Extra clearance for floating search bar
                const SliverToBoxAdapter(child: SizedBox(height: 44)),

                // ── 2. 4-Category Left-Right Sliding Image Carousel ──────────
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          l10n?.browseByCategory ?? 'Browse by Category',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 162,
                        child: ListView(
                          key: const ValueKey('browse_category_carousel'),
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          children: [
                            _CategoryCarouselCard(
                              title: l10n?.categoryRentFlats ?? 'Rent Flats',
                              subtitle: l10n?.catSubRent ?? 'Flats & Seats',
                              icon: Icons.home_work_rounded,
                              imageAsset: 'assets/images/cat_rent_flats.jpg',
                              gradient: const [
                                Color(0xFF10B981),
                                Color(0xFF047857),
                              ],
                              isSelected: selectedCategoryIndex == 1,
                              onTap: () => ref
                                  .read(selectedExploreCategoryProvider.notifier)
                                  .selectCategory(
                                      selectedCategoryIndex == 1 ? 0 : 1),
                            ),
                            const SizedBox(width: 12),
                            _CategoryCarouselCard(
                              title: l10n?.categoryHotelStays ?? 'Hotel Stays',
                              subtitle: l10n?.catSubStay ?? 'Hotels & Resorts',
                              icon: Icons.hotel_rounded,
                              imageAsset: 'assets/images/cat_hotel_stays.jpg',
                              gradient: const [
                                Color(0xFFF59E0B),
                                Color(0xFFD97706),
                              ],
                              isSelected: selectedCategoryIndex == 2,
                              onTap: () => ref
                                  .read(selectedExploreCategoryProvider.notifier)
                                  .selectCategory(
                                      selectedCategoryIndex == 2 ? 0 : 2),
                            ),
                            const SizedBox(width: 12),
                            _CategoryCarouselCard(
                              title:
                                  l10n?.categorySportsTurfs ?? 'Sports Turfs',
                              subtitle: l10n?.catSubTurf ?? 'Hourly Pitches',
                              icon: Icons.sports_soccer_rounded,
                              imageAsset: 'assets/images/cat_sports_turfs.jpg',
                              gradient: const [
                                Color(0xFF14B8A6),
                                Color(0xFF0F766E),
                              ],
                              isSelected: selectedCategoryIndex == 3,
                              onTap: () => ref
                                  .read(selectedExploreCategoryProvider.notifier)
                                  .selectCategory(
                                      selectedCategoryIndex == 3 ? 0 : 3),
                            ),
                            const SizedBox(width: 12),
                            _CategoryCarouselCard(
                              title:
                                  l10n?.categoryBuyProperty ?? 'Buy Property',
                              subtitle: l10n?.catSubBuy ?? 'Verified Deeds',
                              icon: Icons.real_estate_agent_rounded,
                              gradient: const [
                                Color(0xFF38BDF8),
                                Color(0xFF0284C7),
                              ],
                              isSelected: selectedCategoryIndex == 4,
                              onTap: () => ref
                                  .read(selectedExploreCategoryProvider.notifier)
                                  .selectCategory(
                                      selectedCategoryIndex == 4 ? 0 : 4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                // ── 3. Popular Areas Quick Filter Strip ──────────────────────
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          l10n?.popularAreasTitle ?? 'Popular Areas',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _popularAreas.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final area = _popularAreas[index];
                            final isSelected =
                                feedState.searchQuery.toLowerCase() ==
                                    area.toLowerCase();
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                final next = isSelected ? '' : area;
                                _searchController.text = next;
                                ref
                                    .read(exploreFeedProvider.notifier)
                                    .setSearchQuery(next);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isDark
                                          ? AppColors.darkAccentLight
                                          : AppColors.accentLight)
                                      : (isDark
                                          ? AppColors.darkCard
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.accent
                                        : (isDark
                                            ? AppColors.darkBorder
                                            : AppColors.border),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.near_me_rounded,
                                      size: 13,
                                      color: isSelected
                                          ? (isDark
                                              ? AppColors.accent
                                              : AppColors.primary)
                                          : (isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.textSecondary),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      area,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? (isDark
                                                ? AppColors.accent
                                                : AppColors.primary)
                                            : (isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.textPrimary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ── 4. Featured Across Spaces Carousel / Direct Banner ──────
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n?.featuredAcrossSpaces ??
                                    'Featured Across Spaces',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            if (feedState.featuredItems.isNotEmpty)
                              Text(
                                '${feedState.featuredItems.length}',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accent,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (feedState.featuredItems.isNotEmpty)
                        SizedBox(
                          height: 212,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: feedState.featuredItems.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final item = feedState.featuredItems[index];
                              return FeaturedSpotCard(
                                item: item,
                                isFavorite:
                                    feedState.favoriteIds.contains(item.id),
                                onToggleFavorite: () => ref
                                    .read(exploreFeedProvider.notifier)
                                    .toggleFavorite(item.id),
                                onTap: () => showListingQuickViewSheet(
                                  context,
                                  item: item,
                                  isFavorite:
                                      feedState.favoriteIds.contains(item.id),
                                  onToggleFavorite: () => ref
                                      .read(exploreFeedProvider.notifier)
                                      .toggleFavorite(item.id),
                                ),
                              );
                            },
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              gradient: isDark
                                  ? AppColors.darkPrimaryGradient
                                  : AppColors.primaryGradient,
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: (isDark
                                          ? AppColors.accent
                                          : AppColors.primary)
                                      .withValues(alpha: 0.22),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 3.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.accent,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          l10n?.badgeDirect ?? '100% DIRECT',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primaryDark,
                                            letterSpacing: 0.7,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        l10n?.zeroBrokerFeesTitle ??
                                            'Zero Broker Fees Guaranteed',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n?.zeroBrokerFeesSubtitle ??
                                            'Rent family apartments or reserve turfs directly with owners.',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: Colors.white
                                              .withValues(alpha: 0.82),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.14),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.verified_rounded,
                                    color: AppColors.accent,
                                    size: 26,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // ── 5. Category Filter Pills + Latest Spaces Header ──────────
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                l10n?.latestSpacesTitle ?? 'Latest Spaces',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            if (feedState.isLoading)
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: categories.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final cat = categories[index];
                            final isSelected = selectedCategoryIndex == index;
                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.lightImpact();
                                ref
                                    .read(selectedExploreCategoryProvider
                                        .notifier)
                                    .selectCategory(index);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? (isDark
                                          ? AppColors.accent
                                          : AppColors.primary)
                                      : (isDark
                                          ? AppColors.darkCard
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: isSelected
                                        ? (isDark
                                            ? AppColors.accent
                                            : AppColors.primary)
                                        : (isDark
                                            ? AppColors.darkBorder
                                            : AppColors.border),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      cat['icon'] as IconData,
                                      size: 15,
                                      color: isSelected
                                          ? (isDark
                                              ? AppColors.primaryDark
                                              : Colors.white)
                                          : (isDark
                                              ? AppColors.darkTextSecondary
                                              : AppColors.textSecondary),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      cat['title'] as String,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? (isDark
                                                ? AppColors.primaryDark
                                                : Colors.white)
                                            : (isDark
                                                ? AppColors.darkTextPrimary
                                                : AppColors.textPrimary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                // ── 6. Live Feed List / Empty State ──────────────────────────
                if (feedState.items.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = feedState.items[index];
                          return ExploreListingCard(
                            item: item,
                            isFavorite: feedState.favoriteIds.contains(item.id),
                            onToggleFavorite: () => ref
                                .read(exploreFeedProvider.notifier)
                                .toggleFavorite(item.id),
                            onTap: () => showListingQuickViewSheet(
                              context,
                              item: item,
                              isFavorite:
                                  feedState.favoriteIds.contains(item.id),
                              onToggleFavorite: () => ref
                                  .read(exploreFeedProvider.notifier)
                                  .toggleFavorite(item.id),
                            ),
                          );
                        },
                        childCount: feedState.items.length,
                      ),
                    ),
                  )
                else
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 28,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkAccentLight
                                    : AppColors.accentLight,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.travel_explore_rounded,
                                size: 26,
                                color: isDark
                                    ? AppColors.accent
                                    : AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n?.noListingsAvailable ??
                                  'No listings available yet',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              l10n?.noListingsDesc ??
                                  'Check back shortly as verified property owners add new listings.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: () => ref
                                      .read(exploreFeedProvider.notifier)
                                      .loadFeed(),
                                  icon: const Icon(Icons.refresh_rounded,
                                      size: 16),
                                  label: Text(l10n?.refreshFeed ?? 'Refresh'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: isDark
                                        ? AppColors.accent
                                        : AppColors.primary,
                                    side: BorderSide(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.border,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                                if (selectedCategoryIndex != 0 ||
                                    feedState.searchQuery.isNotEmpty ||
                                    feedState.selectedCity != null)
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      _searchController.clear();
                                      ref
                                          .read(exploreFeedProvider.notifier)
                                          .clearFilters();
                                    },
                                    icon: const Icon(Icons.filter_alt_off_rounded,
                                        size: 16),
                                    label: Text(
                                      l10n?.clearFilters ?? 'Clear Filters',
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isDark
                                          ? AppColors.accent
                                          : AppColors.primary,
                                      foregroundColor: isDark
                                          ? AppColors.primaryDark
                                          : Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // ── 7. Host / Owner Quick-Publish CTA Card ───────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 34),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkAccentLight
                            : AppColors.accentLight,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.accent
                                  : AppColors.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.add_business_rounded,
                              color: isDark
                                  ? AppColors.primaryDark
                                  : Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n?.hostBannerTitle ??
                                      'Own a flat, stay, turf or property?',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: isDark
                                        ? AppColors.darkTextPrimary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  l10n?.hostBannerSubtitle ??
                                      'List in 2 minutes with 0% broker fees.',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () =>
                                _showCreateListingPicker(isLoggedIn: isLoggedIn),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  isDark ? AppColors.accent : AppColors.primary,
                              foregroundColor: isDark
                                  ? AppColors.primaryDark
                                  : Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              l10n?.hostBannerCta ?? 'List Now',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryCarouselCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? imageAsset;
  final List<Color> gradient;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryCarouselCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imageAsset,
    required this.gradient,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 192,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? gradient.first
                : (isDark
                    ? AppColors.darkBorder
                    : Colors.white.withValues(alpha: 0.7)),
            width: isSelected ? 2.4 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? gradient.first.withValues(alpha: 0.28)
                  : Colors.black.withValues(alpha: isDark ? 0.30 : 0.10),
              blurRadius: isSelected ? 16 : 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (imageAsset != null)
              Image.asset(
                imageAsset!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _ArchitecturalCategoryFallback(gradient: gradient),
              )
            else
              _ArchitecturalCategoryFallback(gradient: gradient),

            // Editorial scrim for sharp white text contrast
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.14),
                    Colors.black.withValues(alpha: 0.18),
                    Colors.black.withValues(alpha: 0.84),
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),

            // Top badge row
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: gradient,
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(11),
                      boxShadow: [
                        BoxShadow(
                          color: gradient.first.withValues(alpha: 0.40),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 18),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: gradient.first,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 13,
                        color: Colors.white,
                      ),
                    ),
                ],
              ),
            ),

            // Bottom title & subtitle
            Positioned(
              left: 14,
              right: 14,
              bottom: 13,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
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
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArchitecturalCategoryFallback extends StatelessWidget {
  final List<Color> gradient;

  const _ArchitecturalCategoryFallback({required this.gradient});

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
        colors: [Color(0xFF0A2540), Color(0xFF0F3D5E), Color(0xFF06241B)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // Subtle twilight glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: 0.38),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.78, h * 0.24), radius: w * 0.45));
    canvas.drawCircle(Offset(w * 0.78, h * 0.24), w * 0.45, glowPaint);

    // Architectural high-rise silhouettes
    final b1 = Paint()..color = const Color(0xFF0D2F45);
    final b2 = Paint()..color = const Color(0xFF123F5C);
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.30, w * 0.26, h * 0.70), b1);
    canvas.drawRect(Rect.fromLTWH(w * 0.36, h * 0.16, w * 0.30, h * 0.84), b2);
    canvas.drawRect(Rect.fromLTWH(w * 0.68, h * 0.36, w * 0.24, h * 0.64), b1);

    // Illuminated modern glass windows
    final windowPaint = Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.72);
    for (int row = 0; row < 5; row++) {
      for (int col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              w * 0.40 + col * 15.0,
              h * 0.24 + row * 14.0,
              9,
              7,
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

class _CityOptionChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CityOptionChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.accent : AppColors.primary)
              : (isDark ? AppColors.darkSurface : AppColors.background),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? (isDark ? AppColors.accent : AppColors.primary)
                : (isDark ? AppColors.darkBorder : AppColors.border),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected
                ? (isDark ? AppColors.primaryDark : Colors.white)
                : (isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SortOptionTile({
    required this.title,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isSelected
            ? AppColors.accent
            : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: AppColors.accent)
          : null,
    );
  }
}
