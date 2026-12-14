import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import 'listing_form_widgets.dart';

/// Base helper utilities for validation, image picking, and shared form sections.
class ListingFormHelpers {
  ListingFormHelpers._();

  static final ImagePicker picker = ImagePicker();

  static String? requiredMin(String? val, String fieldName, int minLen) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return '$fieldName is required.';
    if (trimmed.length < minLen) {
      return '$fieldName must be at least $minLen characters.';
    }
    return null;
  }

  static String? requiredNumber(String? val, String fieldName, {num min = 0}) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return '$fieldName is required.';
    final num? parsed = num.tryParse(trimmed);
    if (parsed == null) return 'Enter a valid number for $fieldName.';
    if (parsed < min) return '$fieldName must be at least $min.';
    return null;
  }

  static String? optionalNumber(String? val, String fieldName, {num min = 0}) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final num? parsed = num.tryParse(trimmed);
    if (parsed == null) return 'Enter a valid number for $fieldName.';
    if (parsed < min) return '$fieldName must be at least $min.';
    return null;
  }

  static String? requiredPhone(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return 'Contact phone is required.';
    if (trimmed.length < 11) {
      return 'Contact phone must be at least 11 characters.';
    }
    return null;
  }

  static String? optionalEmail(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? optionalUrl(String? val) {
    final trimmed = val?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Enter a valid URL (e.g. https://...)';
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
                  'Choose from Gallery',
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
                  'Take a Photo',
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

  /// Shared Location card section.
  static Widget buildLocationSection({
    required TextEditingController addressController,
    required TextEditingController areaController,
    required TextEditingController cityController,
    required TextEditingController stateOrDistrictController,
    TextEditingController? divisionController,
    required TextEditingController zipController,
    bool useHomeDistrictDivision = false,
  }) {
    return ListingSectionCard(
      title: 'Location',
      icon: Icons.location_on_rounded,
      children: [
        ListingTextField(
          controller: addressController,
          label: 'Street Address',
          hint: 'House 12, Road 4, Block B',
          prefixIcon: Icons.home_outlined,
          isRequired: true,
          validator: (v) => requiredMin(v, 'Address', 2),
        ),
        Row(
          children: [
            Expanded(
              child: ListingTextField(
                controller: areaController,
                label: 'Area / Neighborhood',
                hint: 'Banani',
                isRequired: true,
                validator: (v) => requiredMin(v, 'Area', 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ListingTextField(
                controller: cityController,
                label: 'City',
                hint: 'Dhaka',
                isRequired: true,
                validator: (v) => requiredMin(v, 'City', 2),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: ListingTextField(
                controller: stateOrDistrictController,
                label: useHomeDistrictDivision ? 'District' : 'State / Division',
                hint: 'Dhaka',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ListingTextField(
                controller: zipController,
                label: 'Zip Code',
                hint: '1213',
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        if (useHomeDistrictDivision && divisionController != null)
          ListingTextField(
            controller: divisionController,
            label: 'Division',
            hint: 'Dhaka Division',
          ),
      ],
    );
  }

  /// Shared Contact & Media Links section.
  static Widget buildContactSection({
    required TextEditingController phoneController,
    TextEditingController? whatsappController,
    required TextEditingController emailController,
    required TextEditingController videoUrlController,
    TextEditingController? virtualTourController,
  }) {
    return ListingSectionCard(
      title: 'Contact & Media Links',
      icon: Icons.contact_phone_rounded,
      children: [
        ListingTextField(
          controller: phoneController,
          label: 'Contact Phone',
          hint: '+8801712345678',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          isRequired: true,
          validator: requiredPhone,
        ),
        if (whatsappController != null)
          ListingTextField(
            controller: whatsappController,
            label: 'WhatsApp Number (Optional)',
            hint: '+8801712345678',
            prefixIcon: Icons.chat_outlined,
            keyboardType: TextInputType.phone,
          ),
        ListingTextField(
          controller: emailController,
          label: 'Contact Email (Optional)',
          hint: 'owner@findbookstay.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: optionalEmail,
        ),
        ListingTextField(
          controller: videoUrlController,
          label: 'Video URL (Optional)',
          hint: 'https://youtube.com/...',
          prefixIcon: Icons.play_circle_outline_rounded,
          keyboardType: TextInputType.url,
          validator: optionalUrl,
        ),
        if (virtualTourController != null)
          ListingTextField(
            controller: virtualTourController,
            label: 'Virtual Tour URL (Optional)',
            hint: 'https://...',
            prefixIcon: Icons.view_in_ar_rounded,
            keyboardType: TextInputType.url,
            validator: optionalUrl,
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
    if (!(formKey.currentState?.validate() ?? false)) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text('Please fix the highlighted required fields.'),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    setSubmitting(true);

    try {
      await action();
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context);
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
        const SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          content: Text('Failed to submit listing. Please try again.'),
        ),
      );
    }
  }
}

abstract class ConsumerStatefulWidgetForListing {}
