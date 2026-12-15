import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'listing_form_widgets.dart';
import 'location_selector_sheet.dart';

/// Base helper utilities for validation, image picking, and shared form sections.
class ListingFormHelpers {
  ListingFormHelpers._();

  static final ImagePicker picker = ImagePicker();

  static String? requiredMin(
    String? val,
    String fieldName,
    int minLen, {
    AppLocalizations? l10n,
  }) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n?.fieldIsRequired(fieldName) ?? '$fieldName is required.';
    }
    if (trimmed.length < minLen) {
      return l10n?.fieldMinLength(fieldName, minLen) ??
          '$fieldName must be at least $minLen characters.';
    }
    return null;
  }

  static String? requiredNumber(
    String? val,
    String fieldName, {
    num min = 0,
    AppLocalizations? l10n,
  }) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n?.fieldIsRequired(fieldName) ?? '$fieldName is required.';
    }
    final num? parsed = num.tryParse(trimmed);
    if (parsed == null) {
      return l10n?.fieldValidNumber(fieldName) ??
          'Enter a valid number for $fieldName.';
    }
    if (parsed < min) {
      return l10n?.fieldMinValue(fieldName, min.toString()) ??
          '$fieldName must be at least $min.';
    }
    return null;
  }

  static String? optionalNumber(
    String? val,
    String fieldName, {
    num min = 0,
    AppLocalizations? l10n,
  }) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final num? parsed = num.tryParse(trimmed);
    if (parsed == null) {
      return l10n?.fieldValidNumber(fieldName) ??
          'Enter a valid number for $fieldName.';
    }
    if (parsed < min) {
      return l10n?.fieldMinValue(fieldName, min.toString()) ??
          '$fieldName must be at least $min.';
    }
    return null;
  }

  static String? requiredPhone(String? val, {AppLocalizations? l10n}) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) {
      return l10n?.contactPhoneRequired ?? 'Contact phone is required.';
    }
    if (trimmed.length < 11) {
      return l10n?.contactPhoneMinLength ??
          'Contact phone must be at least 11 characters.';
    }
    return null;
  }

  static String? optionalEmail(String? val, {AppLocalizations? l10n}) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) {
      return l10n?.validEmailError ?? 'Enter a valid email address.';
    }
    return null;
  }

  static String? optionalUrl(String? val, {AppLocalizations? l10n}) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return l10n?.validUrlError ?? 'Enter a valid URL (e.g. https://...)';
    }
    return null;
  }

  static num? parseNum(TextEditingController controller) {
    final trimmed = controller.text.trim();
    if (trimmed.isEmpty) return null;
    return num.tryParse(trimmed);
  }

  static int? parseInt(TextEditingController controller) {
    final trimmed = controller.text.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }

  /// Opens Camera/Gallery sheet to pick a cover image (`featuredImage`).
  static Future<XFile?> showCoverPhotoSheet(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(
                  Icons.photo_library_rounded,
                  color: isDark ? AppColors.accent : AppColors.primary,
                ),
                title: Text(
                  l10n?.chooseFromGallery ?? 'Choose from Gallery',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(
                  Icons.camera_alt_rounded,
                  color: isDark ? AppColors.accent : AppColors.primary,
                ),
                title: Text(
                  l10n?.takeAPhoto ?? 'Take a Photo',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return null;
    try {
      return await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1200,
        imageQuality: 85,
      );
    } catch (_) {
      return null;
    }
  }

  /// Builds standard `location` payload expected by backend schemas.
  static Map<String, dynamic> buildLocationPayload({
    required String address,
    required String area,
    required String city,
    String? stateOrDistrict,
    String? division,
    String? zipCode,
    String country = 'Bangladesh',
    bool useHomeDistrictDivision = false,
  }) {
    final map = <String, dynamic>{
      'address': address.trim(),
      'area': area.trim(),
      'city': city.trim(),
      'country': country.trim().isNotEmpty ? country.trim() : 'Bangladesh',
      'geo': {
        'type': 'Point',
        'coordinates': [90.4125, 23.8103],
      },
    };
    if (stateOrDistrict != null && stateOrDistrict.trim().isNotEmpty) {
      map[useHomeDistrictDivision ? 'district' : 'state'] =
          stateOrDistrict.trim();
    }
    if (useHomeDistrictDivision &&
        division != null &&
        division.trim().isNotEmpty) {
      map['division'] = division.trim();
    }
    if (zipCode != null && zipCode.trim().isNotEmpty) {
      map['zipCode'] = zipCode.trim();
    }
    return map;
  }

  /// Shared Location card section with searchable City/Area picker & live preview.
  static Widget buildLocationSection(
    BuildContext context, {
    required TextEditingController addressController,
    required TextEditingController areaController,
    required TextEditingController cityController,
    required TextEditingController stateOrDistrictController,
    TextEditingController? divisionController,
    required TextEditingController zipController,
    bool useHomeDistrictDivision = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    const quickSpots = <(String area, String city, String division)>[
      ('Banani', 'Dhaka', 'Dhaka Division'),
      ('Gulshan', 'Dhaka', 'Dhaka Division'),
      ('Dhanmondi', 'Dhaka', 'Dhaka Division'),
      ('Bashundhara R/A', 'Dhaka', 'Dhaka Division'),
      ('Uttara', 'Dhaka', 'Dhaka Division'),
      ('Kolatoli', "Cox's Bazar", 'Chattogram Division'),
    ];

    void applyLocation({
      required String city,
      String? area,
      String? division,
    }) {
      HapticFeedback.selectionClick();
      cityController.text = city;
      if (area != null && area.trim().isNotEmpty) {
        areaController.text = area.trim();
      }
      if (stateOrDistrictController.text.trim().isEmpty ||
          useHomeDistrictDivision) {
        stateOrDistrictController.text =
            useHomeDistrictDivision ? city : (division ?? city);
      } else {
        stateOrDistrictController.text = division ?? city;
      }
      if (useHomeDistrictDivision &&
          divisionController != null &&
          division != null) {
        divisionController.text = division;
      }
    }

    return ListingSectionCard(
      title: l10n?.locationSection ?? 'Location',
      icon: Icons.location_on_rounded,
      children: [
        // Interactive City & Neighborhood Quick Picker
        Material(
          color: isDark ? AppColors.darkSurface : AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.accent.withValues(alpha: 0.45)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () async {
              final picked = await showLocationSelectorSheet(
                context,
                initialCity: cityController.text.trim().isEmpty
                    ? null
                    : cityController.text.trim(),
                initialArea: areaController.text.trim().isEmpty
                    ? null
                    : areaController.text.trim(),
                showAllOption: false,
              );
              if (picked == null || picked.city == null) return;
              applyLocation(
                city: picked.city!,
                area: picked.area,
                division: picked.division,
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkAccentLight
                          : AppColors.accentLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.pin_drop_rounded,
                      size: 18,
                      color: isDark ? AppColors.accent : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: ListenableBuilder(
                      listenable: Listenable.merge(
                        [areaController, cityController],
                      ),
                      builder: (context, _) {
                        final area = areaController.text.trim();
                        final city = cityController.text.trim();
                        final summary = [
                          if (area.isNotEmpty) area,
                          if (city.isNotEmpty) city,
                        ].join(', ');
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.tapToPickCityArea ??
                                  'Quick Pick City & Area',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: textPrimary,
                              ),
                            ),
                            Text(
                              summary.isNotEmpty
                                  ? summary
                                  : (l10n?.chooseLocationSubtitle ??
                                      'Pick a city or neighborhood in Bangladesh'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: summary.isNotEmpty
                                    ? (isDark
                                        ? AppColors.accent
                                        : AppColors.primary)
                                    : textSecondary,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // 1-Tap Popular Neighborhood Chips
        ListenableBuilder(
          listenable: Listenable.merge([areaController, cityController]),
          builder: (context, _) {
            final currentArea = areaController.text.trim().toLowerCase();
            final currentCity = cityController.text.trim().toLowerCase();
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: quickSpots.map((spot) {
                  final isSelected = currentArea == spot.$1.toLowerCase() &&
                      currentCity == spot.$2.toLowerCase();
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => applyLocation(
                        city: spot.$2,
                        area: spot.$1,
                        division: spot.$3,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6.5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? AppColors.accent : AppColors.primary)
                              : (isDark
                                  ? AppColors.darkSurface
                                  : AppColors.background),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                            color: isSelected
                                ? (isDark
                                    ? AppColors.accent
                                    : AppColors.primary)
                                : borderColor,
                          ),
                        ),
                        child: Text(
                          spot.$1,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: isSelected
                                ? (isDark
                                    ? AppColors.primaryDark
                                    : Colors.white)
                                : textPrimary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        ListingTextField(
          controller: addressController,
          label: l10n?.streetAddressLabel ?? 'Street Address',
          hint: l10n?.streetAddressHint ?? 'House 12, Road 4, Block B',
          prefixIcon: Icons.home_outlined,
          isRequired: true,
          validator: (v) => requiredMin(
            v,
            l10n?.addressValidationField ?? 'Address',
            2,
            l10n: l10n,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: ListingTextField(
                controller: areaController,
                label: l10n?.areaNeighborhoodLabel ?? 'Area / Neighborhood',
                hint: l10n?.areaHint ?? 'Banani',
                isRequired: true,
                validator: (v) => requiredMin(
                  v,
                  l10n?.areaValidationField ?? 'Area',
                  2,
                  l10n: l10n,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ListingTextField(
                controller: cityController,
                label: l10n?.cityLabel ?? 'City',
                hint: l10n?.cityHint ?? 'Dhaka',
                isRequired: true,
                validator: (v) => requiredMin(
                  v,
                  l10n?.cityValidationField ?? 'City',
                  2,
                  l10n: l10n,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: ListingTextField(
                controller: stateOrDistrictController,
                label: useHomeDistrictDivision
                    ? (l10n?.districtLabel ?? 'District')
                    : (l10n?.stateDivisionLabel ?? 'State / Division'),
                hint: l10n?.cityHint ?? 'Dhaka',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ListingTextField(
                controller: zipController,
                label: l10n?.zipCodeLabel ?? 'Zip Code',
                hint: '1213',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        if (useHomeDistrictDivision && divisionController != null)
          ListingTextField(
            controller: divisionController,
            label: l10n?.divisionLabel ?? 'Division',
            hint: l10n?.divisionHint ?? 'Dhaka Division',
          ),

        // Formatted Full Address Preview
        ListenableBuilder(
          listenable: Listenable.merge(
            [addressController, areaController, cityController],
          ),
          builder: (context, _) {
            final parts = [
              addressController.text.trim(),
              areaController.text.trim(),
              cityController.text.trim(),
            ].where((p) => p.isNotEmpty).toList();
            if (parts.isEmpty) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkAccentLight
                    : AppColors.accentLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 16,
                    color: isDark ? AppColors.accent : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${l10n?.addressPreviewLabel ?? 'Address Preview'}: ${parts.join(', ')}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.accent : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  /// Shared Contact & Media Links section.
  static Widget buildContactSection(
    BuildContext context, {
    required TextEditingController phoneController,
    TextEditingController? whatsappController,
    required TextEditingController emailController,
    required TextEditingController videoUrlController,
    TextEditingController? virtualTourController,
  }) {
    final l10n = AppLocalizations.of(context);
    return ListingSectionCard(
      title: l10n?.contactMediaLinksSection ?? 'Contact & Media Links',
      icon: Icons.contact_phone_rounded,
      children: [
        ListingTextField(
          controller: phoneController,
          label: l10n?.contactPhoneLabel ?? 'Contact Phone',
          hint: '+8801712345678',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          isRequired: true,
          validator: (v) => requiredPhone(v, l10n: l10n),
        ),
        if (whatsappController != null)
          ListingTextField(
            controller: whatsappController,
            label: l10n?.whatsappOptionalLabel ?? 'WhatsApp Number (Optional)',
            hint: '+8801712345678',
            prefixIcon: Icons.chat_outlined,
            keyboardType: TextInputType.phone,
          ),
        ListingTextField(
          controller: emailController,
          label: l10n?.contactEmailOptionalLabel ?? 'Contact Email (Optional)',
          hint: 'owner@findbookstay.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (v) => optionalEmail(v, l10n: l10n),
        ),
        ListingTextField(
          controller: videoUrlController,
          label: l10n?.videoUrlOptionalLabel ?? 'Video URL (Optional)',
          hint: 'https://youtube.com/...',
          prefixIcon: Icons.play_circle_outline_rounded,
          keyboardType: TextInputType.url,
          validator: (v) => optionalUrl(v, l10n: l10n),
        ),
        if (virtualTourController != null)
          ListingTextField(
            controller: virtualTourController,
            label:
                l10n?.virtualTourOptionalLabel ?? 'Virtual Tour URL (Optional)',
            hint: 'https://...',
            prefixIcon: Icons.view_in_ar_rounded,
            keyboardType: TextInputType.url,
            validator: (v) => optionalUrl(v, l10n: l10n),
          ),
      ],
    );
  }

  /// Executes listing submission and shows clean feedback or closes screen.
  static Future<void> executeSubmit(
    BuildContext context, {
    required GlobalKey<FormState> formKey,
    required void Function(bool loading) setSubmitting,
    required Future<Map<String, dynamic>> Function() action,
  }) async {
    final l10n = AppLocalizations.of(context);
    if (!(formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            l10n?.fixHighlightedFields ??
                'Please fix the highlighted required fields.',
          ),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setSubmitting(true);

    try {
      await action();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Text(
            l10n?.listingSubmittedSuccess ??
                'Listing submitted successfully for review!',
            style: GoogleFonts.plusJakartaSans(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (!context.mounted) return;
      setSubmitting(false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(e.userMessage),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      setSubmitting(false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text(
            l10n?.submitListingFailed ??
                'Failed to submit listing. Please try again.',
          ),
        ),
      );
    }
  }
}

abstract class ConsumerStatefulWidgetForListing {}
