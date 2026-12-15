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
import '../../listings/category_listings_screen.dart';
import '../../listings/create_home_screen.dart';
import '../../listings/create_property_screen.dart';
import '../../listings/create_stay_screen.dart';
import '../../listings/create_turf_screen.dart';
import '../../listings/widgets/location_selector_sheet.dart';
import '../providers/home_providers.dart';
import '../widgets/category_showcase_card.dart';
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

  Future<void> _openCitySelector() async {
    final feedState = ref.read(exploreFeedProvider);
    final result = await showLocationSelectorSheet(
      context,
      initialCity: feedState.selectedCity,
      initialArea:
          feedState.searchQuery.isNotEmpty ? feedState.searchQuery : null,
      showAllOption: true,
    );
    if (result == null || !mounted) return;

    final notifier = ref.read(exploreFeedProvider.notifier);
    if (result.isAll) {
      _searchController.clear();
      await notifier.setCity(null);
      await notifier.setSearchQuery('');
      return;
    }

    await notifier.setCity(result.city);
    if (result.area != null && result.area!.trim().isNotEmpty) {
      _searchController.text = result.area!;
      await notifier.setSearchQuery(result.area!);
    } else if (_searchController.text.isNotEmpty) {
      _searchController.clear();
      await notifier.setSearchQuery('');
    }
  }

  void _openCategoryScreen(int categoryIndex) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CategoryListingsScreen(initialCategoryIndex: categoryIndex),
      ),
    );
  }

  void _openFilterAndSortSheet() {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedCat = ref.read(selectedExploreCategoryProvider);

    final typeOptions = [
      (
        index: 0,
        title: l10n?.categoryAllSpaces ?? 'All Spaces',
        subtitle: l10n?.exploreSearchSubtext ??
            'Flats · Bachelor seats · Hotels · Sports turfs',
        icon: Icons.grid_view_rounded,
        color: AppColors.accent,
      ),
      (
        index: 1,
        title: l10n?.categoryRentFlats ?? 'Rent Flats',
        subtitle: l10n?.catSubRent ?? 'Flats & Seats',
        icon: Icons.home_work_rounded,
        color: const Color(0xFF10B981),
      ),
      (
        index: 2,
        title: l10n?.categoryHotelStays ?? 'Hotel Stays',
        subtitle: l10n?.catSubStay ?? 'Hotels & Resorts',
        icon: Icons.hotel_rounded,
        color: const Color(0xFFF59E0B),
      ),
      (
        index: 3,
        title: l10n?.categorySportsTurfs ?? 'Sports Turfs',
        subtitle: l10n?.catSubTurf ?? 'Hourly Pitches',
        icon: Icons.sports_soccer_rounded,
        color: const Color(0xFF14B8A6),
      ),
      (
        index: 4,
        title: l10n?.categoryBuyProperty ?? 'Buy Property',
        subtitle: l10n?.catSubBuy ?? 'Verified Deeds',
        icon: Icons.real_estate_agent_rounded,
        color: const Color(0xFF0EA5E9),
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
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n?.filterByTypeTitle ?? 'Select Listing Type',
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
                for (final opt in typeOptions)
                  _TypeFilterTile(
                    title: opt.title,
                    subtitle: opt.subtitle,
                    icon: opt.icon,
                    accentColor: opt.color,
                    isSelected: selectedCat == opt.index,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      ref
                          .read(selectedExploreCategoryProvider.notifier)
                          .selectCategory(opt.index);
                      Navigator.of(ctx).pop();
                    },
                  ),
              ],
            ),
          ),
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
                // ── 1. Clean Brand Top Bar, Greeting & Search ────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      MediaQuery.of(context).padding.top + 14,
                      20,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Logo + FindBookStay. Wordmark | Messages + Auth Chip
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkBorder
                                      : AppColors.border,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: isDark ? 0.25 : 0.06,
                                    ),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/icon.png',
                                fit: BoxFit.cover,
                                cacheWidth: 120,
                                errorBuilder: (_, _, _) => Container(
                                  color: isDark
                                      ? AppColors.accent
                                      : AppColors.primary,
                                  child: Icon(
                                    Icons.holiday_village_rounded,
                                    color: isDark
                                        ? AppColors.primaryDark
                                        : Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: RichText(
                                    maxLines: 1,
                                    text: TextSpan(
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 19.5,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.primaryDark,
                                        letterSpacing: -0.5,
                                      ),
                                      children: const [
                                        TextSpan(text: 'FindBookStay'),
                                        TextSpan(
                                          text: '.',
                                          style: TextStyle(
                                            color: AppColors.accent,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Messages / Inbox Button (preserving Tooltip 'Inbox')
                            Tooltip(
                              message: l10n?.navInbox ?? 'Inbox',
                              child: Material(
                                color: isDark
                                    ? AppColors.darkCard
                                    : Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: BorderSide(
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.border,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => const InboxTab(),
                                      ),
                                    );
                                  },
                                  child: SizedBox(
                                    width: 38,
                                    height: 38,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.center,
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 18,
                                          color: isDark
                                              ? AppColors.accent
                                              : AppColors.primary,
                                        ),
                                        if (isLoggedIn)
                                          Positioned(
                                            top: 7,
                                            right: 7,
                                            child: Container(
                                              width: 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: AppColors.accent,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: isDark
                                                      ? AppColors.darkCard
                                                      : Colors.white,
                                                  width: 1.2,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // User Avatar (Signed In) or Sign In Pill (Guest)
                            if (isLoggedIn)
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkAccentLight
                                      : AppColors.accentLight,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.accent
                                        .withValues(alpha: 0.6),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    displayName[0].toUpperCase(),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppColors.accent
                                          : AppColors.primary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SignInScreen(),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 38,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkCard
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkBorder
                                          : AppColors.border,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.warning,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        l10n?.signIn ?? 'Sign In',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppColors.darkTextPrimary
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Row 2: Greeting + Hero Headline + City Filter Selector
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (isLoggedIn)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 3),
                                      child: Text(
                                        l10n?.userGreeting(displayName) ??
                                            'Hi, $displayName',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: isDark
                                              ? AppColors.accent
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    l10n?.homeHeroSubtitle ??
                                        'Find your next space',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 22.5,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                      letterSpacing: -0.5,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n?.exploreSearchSubtext ??
                                        'Flats · Bachelor seats · Hotels · Sports turfs',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            GestureDetector(
                              key: const ValueKey('home_location_pill'),
                              onTap: _openCitySelector,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7.5,
                                ),
                                decoration: BoxDecoration(
                                  color: feedState.selectedCity != null
                                      ? (isDark
                                          ? AppColors.darkAccentLight
                                          : AppColors.accentLight)
                                      : (isDark
                                          ? AppColors.darkCard
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: feedState.selectedCity != null
                                        ? AppColors.accent
                                            .withValues(alpha: 0.65)
                                        : (isDark
                                            ? AppColors.darkBorder
                                            : AppColors.border),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on_rounded,
                                      size: 14,
                                      color: isDark
                                          ? AppColors.accent
                                          : AppColors.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 132),
                                      child: Text(
                                        feedState.selectedCity != null
                                            ? (feedState.searchQuery.isNotEmpty
                                                ? '${feedState.searchQuery}, ${feedState.selectedCity}'
                                                : feedState.selectedCity!)
                                            : (l10n?.allCities ?? 'All Cities'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: feedState.selectedCity != null
                                              ? (isDark
                                                  ? AppColors.accent
                                                  : AppColors.primary)
                                              : (isDark
                                                  ? AppColors.darkTextPrimary
                                                  : AppColors.textPrimary),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 2),
                                    Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 15,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Row 3: Search & Filter Bar
                        Container(
                          height: 52,
                          padding: const EdgeInsets.only(left: 14, right: 7),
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
                                  alpha: isDark ? 0.25 : 0.05,
                                ),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                size: 21,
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
                                key: const ValueKey('search_type_filter_button'),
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
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                // ── 2. 4-Category 2x2 Visual Showcase Grid ──────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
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
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CategoryShowcaseCard(
                                index: 0,
                                title: l10n?.categoryRentFlats ?? 'Rent Flats',
                                subtitle: l10n?.catSubRent ?? 'Flats & Seats',
                                icon: Icons.home_work_rounded,
                                imageAsset: 'assets/images/cat_rent_flats.jpg',
                                gradient: const [
                                  Color(0xFF10B981),
                                  Color(0xFF047857),
                                ],
                                onTap: () => _openCategoryScreen(1),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CategoryShowcaseCard(
                                index: 1,
                                title:
                                    l10n?.categoryHotelStays ?? 'Hotel Stays',
                                subtitle:
                                    l10n?.catSubStay ?? 'Hotels & Resorts',
                                icon: Icons.hotel_rounded,
                                imageAsset: 'assets/images/cat_hotel_stays.jpg',
                                gradient: const [
                                  Color(0xFFF59E0B),
                                  Color(0xFFD97706),
                                ],
                                onTap: () => _openCategoryScreen(2),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: CategoryShowcaseCard(
                                index: 2,
                                title:
                                    l10n?.categorySportsTurfs ?? 'Sports Turfs',
                                subtitle:
                                    l10n?.catSubTurf ?? 'Hourly Pitches',
                                icon: Icons.sports_soccer_rounded,
                                imageAsset:
                                    'assets/images/cat_sports_turfs.jpg',
                                gradient: const [
                                  Color(0xFF14B8A6),
                                  Color(0xFF0F766E),
                                ],
                                onTap: () => _openCategoryScreen(3),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CategoryShowcaseCard(
                                index: 3,
                                title:
                                    l10n?.categoryBuyProperty ?? 'Buy Property',
                                subtitle: l10n?.catSubBuy ?? 'Verified Deeds',
                                icon: Icons.real_estate_agent_rounded,
                                gradient: const [
                                  Color(0xFF38BDF8),
                                  Color(0xFF0284C7),
                                ],
                                onTap: () => _openCategoryScreen(4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

                // ── 6. Left-Right Sliding Listings Carousel / Empty State ──
                if (feedState.items.isNotEmpty)
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: 318,
                      child: ListView.separated(
                        key: const ValueKey('latest_spaces_carousel'),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: feedState.items.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 14),
                        itemBuilder: (context, index) {
                          final item = feedState.items[index];
                          return ExploreListingCard(
                            width: 282,
                            margin: EdgeInsets.zero,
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
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 112),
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

class _TypeFilterTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeFilterTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 6),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: accentColor, size: 20),
        ),
        title: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w700,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.textSecondary,
          ),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: accentColor)
            : Icon(
                Icons.radio_button_unchecked_rounded,
                size: 20,
                color: isDark ? AppColors.darkBorder : AppColors.border,
              ),
      ),
    );
  }
}
