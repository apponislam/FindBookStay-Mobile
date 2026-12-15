import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/app_formatters.dart';
import '../../features/listings/domain/explore_listing_item.dart';
import '../../features/listings/presentation/providers/listing_providers.dart';
import '../../l10n/app_localizations.dart';
import '../home/providers/home_providers.dart';
import '../home/widgets/explore_listing_card.dart';
import 'widgets/location_selector_sheet.dart';

/// Dedicated full-control Category Explorer Screen opened from the Home screen's
/// Browse by Category cards (Rent Flats, Hotel Stays, Sports Turfs, Buy Property).
class CategoryListingsScreen extends ConsumerStatefulWidget {
  final int initialCategoryIndex;

  const CategoryListingsScreen({
    super.key,
    required this.initialCategoryIndex,
  });

  @override
  ConsumerState<CategoryListingsScreen> createState() =>
      _CategoryListingsScreenState();
}

class _CategoryListingsScreenState
    extends ConsumerState<CategoryListingsScreen> {
  final TextEditingController _searchController = TextEditingController();

  late int _categoryIndex;
  String? _selectedCity;
  String? _selectedSubType;
  late RangeValues _budgetRange;
  bool _verifiedOnly = false;
  ExploreSortOption _sortOption = ExploreSortOption.newest;

  bool _isLoading = true;
  List<ExploreListingItem> _allFetched = const [];
  final Set<String> _favoriteIds = {};

  static const List<String> _cities = [
    'Dhaka',
    'Chattogram',
    "Cox's Bazar",
    'Sylhet',
    'Rajshahi',
    'Khulna',
  ];

  double get _budgetMaxLimit => switch (_categoryIndex) {
        1 => 100000,
        2 => 30000,
        3 => 10000,
        4 => 50000000,
        _ => 100000,
      };

  bool get _hasCustomBudget =>
      _budgetRange.start > 0 || _budgetRange.end < _budgetMaxLimit;

  @override
  void initState() {
    super.initState();
    _categoryIndex = widget.initialCategoryIndex.clamp(1, 4);
    _budgetRange = RangeValues(0, _budgetMaxLimit);
    Future.microtask(_fetchCategoryItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategoryItems() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final repo = ref.read(listingRepositoryProvider);
      final query = _searchController.text.trim();
      final results = await repo.fetchExploreListings(
        categoryIndex: _categoryIndex,
        searchTerm: query.isEmpty ? null : query,
        city: _selectedCity,
        featuredOnly: false,
      );
      if (!mounted) return;
      setState(() {
        _allFetched = results;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  List<String> _subTypeOptions(int categoryIndex) => switch (categoryIndex) {
        1 => const [
            'Family Flat',
            'Bachelor Seat',
            'Single Room',
            'Sublet',
            'Studio Apartment',
            'Hostel',
          ],
        2 => const [
            'Hotel',
            'Resort',
            'Guest House',
            'Holiday Home',
            'Serviced Apartment',
          ],
        3 => const [
            'Football',
            'Cricket',
            'Badminton',
            'Basketball',
            'Multi Sport',
          ],
        4 => const [
            'Apartment',
            'Duplex',
            'Building',
            'Residential Plot',
            'Commercial Space',
          ],
        _ => const [],
      };

  List<ExploreListingItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _allFetched.where((item) {
      if (_verifiedOnly && !item.isVerified) return false;
      if (_hasCustomBudget) {
        if (item.price < _budgetRange.start || item.price > _budgetRange.end) {
          return false;
        }
      }
      if (_selectedSubType != null &&
          item.subTypeLabel.toLowerCase() != _selectedSubType!.toLowerCase()) {
        return false;
      }
      if (_selectedCity != null &&
          item.city.toLowerCase() != _selectedCity!.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchTitle = item.title.toLowerCase().contains(query);
        final matchArea = item.area.toLowerCase().contains(query);
        final matchAddress = item.address.toLowerCase().contains(query);
        if (!matchTitle && !matchArea && !matchAddress) return false;
      }
      return true;
    }).toList();

    switch (_sortOption) {
      case ExploreSortOption.priceLow:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ExploreSortOption.priceHigh:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ExploreSortOption.newest:
        filtered.sort((a, b) {
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
    }
    return filtered;
  }

  String _categoryTitle(AppLocalizations? l10n, int index) => switch (index) {
        1 => l10n?.categoryRentFlats ?? 'Rent Flats',
        2 => l10n?.categoryHotelStays ?? 'Hotel Stays',
        3 => l10n?.categorySportsTurfs ?? 'Sports Turfs',
        4 => l10n?.categoryBuyProperty ?? 'Buy Property',
        _ => l10n?.categoryAllSpaces ?? 'All Spaces',
      };

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _selectedCity = null;
      _selectedSubType = null;
      _budgetRange = RangeValues(0, _budgetMaxLimit);
      _verifiedOnly = false;
      _sortOption = ExploreSortOption.newest;
    });
    _fetchCategoryItems();
  }

  void _openFullFiltersSheet() {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeCode = Localizations.localeOf(context).languageCode;
    final subTypes = _subTypeOptions(_categoryIndex);
    final maxBound = _budgetMaxLimit;

    String? tempCity = _selectedCity;
    String? tempSubType = _selectedSubType;
    RangeValues tempBudgetRange = _budgetRange;
    bool tempVerified = _verifiedOnly;
    ExploreSortOption tempSort = _sortOption;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final textPrimary =
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
          final textSecondary =
              isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
          final bool isAnyBudget =
              tempBudgetRange.start <= 0 && tempBudgetRange.end >= maxBound;

          return Material(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.86,
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              isDark ? AppColors.darkBorder : AppColors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n?.filterControlsTitle ??
                                'Filters & Controls',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setModalState(() {
                              tempCity = null;
                              tempSubType = null;
                              tempBudgetRange = RangeValues(0, maxBound);
                              tempVerified = false;
                              tempSort = ExploreSortOption.newest;
                            });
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
                    const SizedBox(height: 14),

                    // Sub-Type
                    Text(
                      l10n?.subTypeLabel ?? 'Sub-Type',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SheetFilterChip(
                          label: l10n?.allTypes ?? 'All',
                          isSelected: tempSubType == null,
                          onTap: () =>
                              setModalState(() => tempSubType = null),
                        ),
                        ...subTypes.map(
                          (st) => _SheetFilterChip(
                            label: st,
                            isSelected: tempSubType == st,
                            onTap: () => setModalState(() => tempSubType = st),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // City / Area Selector Card
                    Text(
                      l10n?.chooseLocationTitle ?? 'Choose Location',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Material(
                      color:
                          isDark ? AppColors.darkSurface : AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: tempCity != null
                              ? AppColors.accent
                              : (isDark
                                  ? AppColors.darkBorder
                                  : AppColors.border),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        onTap: () async {
                          final picked = await showLocationSelectorSheet(
                            ctx,
                            initialCity: tempCity,
                            showAllOption: true,
                          );
                          if (picked == null) return;
                          setModalState(() {
                            tempCity = picked.city;
                          });
                          if (picked.area != null &&
                              picked.area!.trim().isNotEmpty) {
                            _searchController.text = picked.area!;
                          } else if (picked.isAll) {
                            _searchController.clear();
                          }
                        },
                        dense: true,
                        leading: Icon(
                          Icons.location_on_rounded,
                          color: isDark ? AppColors.accent : AppColors.primary,
                        ),
                        title: Text(
                          tempCity ?? (l10n?.allCities ?? 'All Cities'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n?.chooseLocationSubtitle ??
                              'Pick a city or neighborhood in Bangladesh',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SheetFilterChip(
                          label: l10n?.allCities ?? 'All Cities',
                          isSelected: tempCity == null,
                          onTap: () => setModalState(() => tempCity = null),
                        ),
                        ..._cities.map(
                          (city) => _SheetFilterChip(
                            label: city,
                            isSelected: tempCity == city,
                            onTap: () => setModalState(() => tempCity = city),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Interactive Budget Range Slider
                    Row(
                      children: [
                        Text(
                          l10n?.budgetRangeLabel ?? 'Budget Range',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: textPrimary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkAccentLight
                                : AppColors.accentLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isAnyBudget
                                ? (l10n?.anyBudget ?? 'Any Budget')
                                : '${AppFormatters.formatCurrency(tempBudgetRange.start.round(), locale: localeCode)} — ${AppFormatters.formatCurrency(tempBudgetRange.end.round(), locale: localeCode)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color:
                                  isDark ? AppColors.accent : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(ctx).copyWith(
                        activeTrackColor:
                            isDark ? AppColors.accent : AppColors.primary,
                        inactiveTrackColor:
                            isDark ? AppColors.darkBorder : AppColors.border,
                        thumbColor:
                            isDark ? AppColors.accent : AppColors.primary,
                        overlayColor:
                            AppColors.accent.withValues(alpha: 0.16),
                      ),
                      child: RangeSlider(
                        key: const ValueKey('budget_range_slider'),
                        values: tempBudgetRange,
                        min: 0,
                        max: maxBound,
                        divisions: 20,
                        labels: RangeLabels(
                          AppFormatters.formatCurrency(
                            tempBudgetRange.start.round(),
                            locale: localeCode,
                          ),
                          AppFormatters.formatCurrency(
                            tempBudgetRange.end.round(),
                            locale: localeCode,
                          ),
                        ),
                        onChanged: (values) =>
                            setModalState(() => tempBudgetRange = values),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Verified Only Toggle
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n?.verifiedOnlyLabel ?? 'Verified Only',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textPrimary,
                        ),
                      ),
                      activeTrackColor: AppColors.accent,
                      value: tempVerified,
                      onChanged: (v) => setModalState(() => tempVerified = v),
                    ),
                    const SizedBox(height: 10),

                    // Sort Listings
                    Text(
                      l10n?.sortByTitle ?? 'Sort Listings',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SheetFilterChip(
                          label: l10n?.sortNewest ?? 'Newest First',
                          isSelected: tempSort == ExploreSortOption.newest,
                          onTap: () => setModalState(
                              () => tempSort = ExploreSortOption.newest),
                        ),
                        _SheetFilterChip(
                          label: l10n?.sortPriceLow ?? 'Price: Low to High',
                          isSelected: tempSort == ExploreSortOption.priceLow,
                          onTap: () => setModalState(
                              () => tempSort = ExploreSortOption.priceLow),
                        ),
                        _SheetFilterChip(
                          label: l10n?.sortPriceHigh ?? 'Price: High to Low',
                          isSelected: tempSort == ExploreSortOption.priceHigh,
                          onTap: () => setModalState(
                              () => tempSort = ExploreSortOption.priceHigh),
                        ),
                      ],
                    ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final cityChanged = tempCity != _selectedCity;
                          setState(() {
                            _selectedCity = tempCity;
                            _selectedSubType = tempSubType;
                            _budgetRange = tempBudgetRange;
                            _verifiedOnly = tempVerified;
                            _sortOption = tempSort;
                          });
                          Navigator.of(ctx).pop();
                          if (cityChanged) {
                            _fetchCategoryItems();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isDark ? AppColors.accent : AppColors.primary,
                          foregroundColor:
                              isDark ? AppColors.primaryDark : Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          l10n?.applyFiltersBtn ?? 'Apply Filters',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(themeModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final items = _filteredItems;
    final subTypes = _subTypeOptions(_categoryIndex);

    final activeFilterCount = (_selectedCity != null ? 1 : 0) +
        (_selectedSubType != null ? 1 : 0) +
        (_hasCustomBudget ? 1 : 0) +
        (_verifiedOnly ? 1 : 0) +
        (_sortOption != ExploreSortOption.newest ? 1 : 0);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 19,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        title: Text(
          _categoryTitle(l10n, _categoryIndex),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                l10n?.resultsFoundCount(items.length) ??
                    '${items.length} space(s) found',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Search + Full Filter Trigger
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: isDark ? AppColors.accent : AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            textInputAction: TextInputAction.search,
                            onChanged: (_) => setState(() {}),
                            onSubmitted: (_) => _fetchCategoryItems(),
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
                                fontSize: 12.5,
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
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            child: Icon(
                              Icons.close_rounded,
                              size: 17,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  key: const ValueKey('category_full_filters_button'),
                  onTap: _openFullFiltersSheet,
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.accent : AppColors.primary,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color:
                              isDark ? AppColors.primaryDark : Colors.white,
                        ),
                        if (activeFilterCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.primaryDark
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$activeFilterCount',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Focused Sub-Type Quick Filter Chips (tailored only to selected category)
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: subTypes.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final isAll = idx == 0;
                final label =
                    isAll ? (l10n?.allTypes ?? 'All') : subTypes[idx - 1];
                final isSelected =
                    isAll ? _selectedSubType == null : _selectedSubType == label;
                return _SheetFilterChip(
                  label: label,
                  isSelected: isSelected,
                  compact: true,
                  minWidth: isAll ? 54 : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      _selectedSubType = isAll ? null : label;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Results Feed
          Expanded(
            child: RefreshIndicator(
              color: AppColors.accent,
              onRefresh: _fetchCategoryItems,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            const SizedBox(height: 48),
                            Icon(
                              Icons.travel_explore_rounded,
                              size: 46,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n?.noListingsAvailable ??
                                  'No listings available yet',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppColors.darkTextPrimary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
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
                            const SizedBox(height: 18),
                            Center(
                              child: Wrap(
                                spacing: 10,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: _fetchCategoryItems,
                                    icon: const Icon(Icons.refresh_rounded,
                                        size: 16),
                                    label: Text(l10n?.refreshFeed ?? 'Refresh'),
                                  ),
                                  if (activeFilterCount > 0 ||
                                      _searchController.text.isNotEmpty)
                                    ElevatedButton.icon(
                                      onPressed: _clearAllFilters,
                                      icon: const Icon(
                                          Icons.filter_alt_off_rounded,
                                          size: 16),
                                      label: Text(l10n?.clearFilters ??
                                          'Clear Filters'),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return ExploreListingCard(
                              item: item,
                              isFavorite: _favoriteIds.contains(item.id),
                              onToggleFavorite: () {
                                setState(() {
                                  if (_favoriteIds.contains(item.id)) {
                                    _favoriteIds.remove(item.id);
                                  } else {
                                    _favoriteIds.add(item.id);
                                  }
                                });
                              },
                              onTap: () => showListingQuickViewSheet(
                                context,
                                item: item,
                                isFavorite: _favoriteIds.contains(item.id),
                                onToggleFavorite: () {
                                  setState(() {
                                    if (_favoriteIds.contains(item.id)) {
                                      _favoriteIds.remove(item.id);
                                    } else {
                                      _favoriteIds.add(item.id);
                                    }
                                  });
                                },
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;
  final double? minWidth;

  const _SheetFilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
    this.minWidth,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(compact ? 19 : 14);
    final bgColor = isSelected
        ? (isDark ? AppColors.accent : AppColors.primary)
        : (compact
            ? (isDark ? AppColors.darkCard : Colors.white)
            : (isDark ? AppColors.darkSurface : AppColors.background));
    final borderColor = isSelected
        ? (isDark ? AppColors.accent : AppColors.primary)
        : (isDark ? AppColors.darkBorder : AppColors.border);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(
            minWidth: minWidth ?? 0,
            minHeight: compact ? 38 : 36,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 15 : 13,
            vertical: compact ? 0 : 8,
          ),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: Center(
            widthFactor: 1.0,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                height: 1.15,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? (isDark ? AppColors.primaryDark : Colors.white)
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
