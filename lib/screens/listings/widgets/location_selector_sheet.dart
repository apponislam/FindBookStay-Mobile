import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

/// Selected city/area/division returned by [showLocationSelectorSheet].
class LocationSelectionResult {
  final String? city;
  final String? area;
  final String? division;

  const LocationSelectionResult({
    this.city,
    this.area,
    this.division,
  });

  bool get isAll => city == null && area == null;
}

/// Curated city -> neighborhoods group for quick Bangladesh address selection.
class BdLocationGroup {
  final String city;
  final String division;
  final List<String> areas;

  const BdLocationGroup({
    required this.city,
    required this.division,
    required this.areas,
  });
}

const List<BdLocationGroup> bdLocationGroups = [
  BdLocationGroup(
    city: 'Dhaka',
    division: 'Dhaka Division',
    areas: [
      'Banani',
      'Gulshan',
      'Dhanmondi',
      'Bashundhara R/A',
      'Uttara',
      'Mirpur',
      'Mohammadpur',
      'Mohakhali',
      'Badda',
      'Motijheel',
    ],
  ),
  BdLocationGroup(
    city: 'Chattogram',
    division: 'Chattogram Division',
    areas: [
      'GEC Circle',
      'Nasirabad',
      'Khulshi',
      'Agrabad',
      'Halishahar',
      'Panchlaish',
    ],
  ),
  BdLocationGroup(
    city: "Cox's Bazar",
    division: 'Chattogram Division',
    areas: [
      'Kolatoli',
      'Marine Drive',
      'Laboni Point',
      'Sugandha Point',
      'Inani',
    ],
  ),
  BdLocationGroup(
    city: 'Sylhet',
    division: 'Sylhet Division',
    areas: [
      'Zindabazar',
      'Amberkhana',
      'Shahjalal Upashahar',
      'Shibganj',
    ],
  ),
  BdLocationGroup(
    city: 'Rajshahi',
    division: 'Rajshahi Division',
    areas: [
      'Shaheb Bazar',
      'Padma Residential',
      'Uposhohor',
    ],
  ),
  BdLocationGroup(
    city: 'Khulna',
    division: 'Khulna Division',
    areas: [
      'Sonadanga',
      'Shib Bari',
      'Khalishpur',
    ],
  ),
  BdLocationGroup(
    city: 'Barishal',
    division: 'Barishal Division',
    areas: [
      'Sadar Road',
      'Band Road',
      'Rupatali',
    ],
  ),
  BdLocationGroup(
    city: 'Rangpur',
    division: 'Rangpur Division',
    areas: [
      'Jahaj Company More',
      'Dhap',
      'Modern More',
    ],
  ),
];

/// Opens a polished, searchable City & Neighborhood selection modal sheet.
Future<LocationSelectionResult?> showLocationSelectorSheet(
  BuildContext context, {
  String? initialCity,
  String? initialArea,
  bool showAllOption = true,
}) {
  return showModalBottomSheet<LocationSelectionResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LocationSelectorSheetBody(
      initialCity: initialCity,
      initialArea: initialArea,
      showAllOption: showAllOption,
    ),
  );
}

class _LocationSelectorSheetBody extends StatefulWidget {
  final String? initialCity;
  final String? initialArea;
  final bool showAllOption;

  const _LocationSelectorSheetBody({
    this.initialCity,
    this.initialArea,
    required this.showAllOption,
  });

  @override
  State<_LocationSelectorSheetBody> createState() =>
      _LocationSelectorSheetBodyState();
}

class _LocationSelectorSheetBodyState
    extends State<_LocationSelectorSheetBody> {
  final TextEditingController _searchController = TextEditingController();
  late String _expandedCity;

  @override
  void initState() {
    super.initState();
    _expandedCity =
        (widget.initialCity != null && widget.initialCity!.trim().isNotEmpty)
            ? widget.initialCity!.trim()
            : 'Dhaka';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final surface = isDark ? AppColors.darkCard : Colors.white;
    final innerSurface = isDark ? AppColors.darkSurface : AppColors.background;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final query = _searchController.text.trim().toLowerCase();
    final filteredGroups = bdLocationGroups.where((group) {
      if (query.isEmpty) return true;
      if (group.city.toLowerCase().contains(query)) return true;
      if (group.division.toLowerCase().contains(query)) return true;
      return group.areas.any((a) => a.toLowerCase().contains(query));
    }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.84,
        ),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkAccentLight
                                : AppColors.accentLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            size: 20,
                            color:
                                isDark ? AppColors.accent : AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.chooseLocationTitle ?? 'Choose Location',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w800,
                                  color: textPrimary,
                                ),
                              ),
                              Text(
                                l10n?.chooseLocationSubtitle ??
                                    'Pick a city or neighborhood in Bangladesh',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Instant Location Search Box
                    Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: innerSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            size: 19,
                            color:
                                isDark ? AppColors.accent : AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: l10n?.searchLocationHint ??
                                    'Search city or area (e.g. Banani, Dhaka)...',
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  color: textSecondary,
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
                                color: textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // City & Area Directory List
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 22),
                  children: [
                    if (widget.showAllOption && query.isEmpty) ...[
                      Material(
                        color: (widget.initialCity == null &&
                                (widget.initialArea == null ||
                                    widget.initialArea!.isEmpty))
                            ? (isDark
                                ? AppColors.darkAccentLight
                                : AppColors.accentLight)
                            : innerSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: (widget.initialCity == null &&
                                    (widget.initialArea == null ||
                                        widget.initialArea!.isEmpty))
                                ? AppColors.accent
                                : borderColor,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop(
                              const LocationSelectionResult(
                                city: null,
                                area: null,
                                division: null,
                              ),
                            );
                          },
                          leading: Icon(
                            Icons.public_rounded,
                            color:
                                isDark ? AppColors.accent : AppColors.primary,
                          ),
                          title: Text(
                            l10n?.allBangladeshLabel ??
                                'All Bangladesh (Every City)',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          trailing: (widget.initialCity == null &&
                                  (widget.initialArea == null ||
                                      widget.initialArea!.isEmpty))
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.accent,
                                  size: 20,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (filteredGroups.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          l10n?.noMatchingLocations ??
                              'No matching city or area found',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: textSecondary,
                          ),
                        ),
                      )
                    else
                      for (final group in filteredGroups)
                        _buildCityGroupCard(
                          context,
                          group: group,
                          query: query,
                          isDark: isDark,
                          surface: innerSurface,
                          borderColor: borderColor,
                          textPrimary: textPrimary,
                          textSecondary: textSecondary,
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityGroupCard(
    BuildContext context, {
    required BdLocationGroup group,
    required String query,
    required bool isDark,
    required Color surface,
    required Color borderColor,
    required Color textPrimary,
    required Color textSecondary,
  }) {
    final isCitySelected =
        widget.initialCity?.toLowerCase() == group.city.toLowerCase();
    final isExpanded = query.isNotEmpty || _expandedCity == group.city;

    final visibleAreas = query.isEmpty
        ? group.areas
        : group.areas
            .where((a) =>
                a.toLowerCase().contains(query) ||
                group.city.toLowerCase().contains(query))
            .toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCitySelected ? AppColors.accent : borderColor,
          width: isCitySelected ? 1.4 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                if (_expandedCity == group.city && query.isEmpty) {
                  Navigator.of(context).pop(
                    LocationSelectionResult(
                      city: group.city,
                      division: group.division,
                    ),
                  );
                } else {
                  setState(() => _expandedCity = group.city);
                }
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_city_rounded,
                      size: 18,
                      color: isCitySelected
                          ? AppColors.accent
                          : (isDark
                              ? AppColors.darkTextSecondary
                              : AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.city,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          Text(
                            group.division,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        Navigator.of(context).pop(
                          LocationSelectionResult(
                            city: group.city,
                            division: group.division,
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        isCitySelected ? '✓ ${group.city}' : group.city,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.accent : AppColors.primary,
                        ),
                      ),
                    ),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isExpanded && visibleAreas.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: visibleAreas.map((area) {
                  final isAreaSelected = isCitySelected &&
                      widget.initialArea?.toLowerCase() == area.toLowerCase();
                  return GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.of(context).pop(
                        LocationSelectionResult(
                          city: group.city,
                          area: area,
                          division: group.division,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6.5,
                      ),
                      decoration: BoxDecoration(
                        color: isAreaSelected
                            ? (isDark ? AppColors.accent : AppColors.primary)
                            : (isDark ? AppColors.darkCard : Colors.white),
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: isAreaSelected
                              ? (isDark ? AppColors.accent : AppColors.primary)
                              : borderColor,
                        ),
                      ),
                      child: Text(
                        area,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          fontWeight: isAreaSelected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isAreaSelected
                              ? (isDark ? AppColors.primaryDark : Colors.white)
                              : textPrimary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
