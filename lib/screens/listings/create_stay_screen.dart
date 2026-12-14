import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/listings/presentation/providers/listing_providers.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/listing_form_base.dart';
import 'widgets/listing_form_widgets.dart';

/// Create Form for Hotels, Resorts & Stays (`POST /api/v1/stays`) matching `stay.validation.ts`.
class CreateStayScreen extends ConsumerStatefulWidget {
  const CreateStayScreen({super.key});

  @override
  ConsumerState<CreateStayScreen> createState() => _CreateStayScreenState();
}

class _CreateStayScreenState extends ConsumerState<CreateStayScreen> {
  final _formKey = GlobalKey<FormState>();

  String _stayType = 'HOTEL';
  String _roomType = 'DELUXE';
  String _priceUnit = 'PER_NIGHT';
  String _cancellationPolicy = 'FLEXIBLE';

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _securityDepositController = TextEditingController();
  final _extraGuestPriceController = TextEditingController();
  final _maxGuestsController = TextEditingController(text: '2');
  final _bedCountController = TextEditingController(text: '1');
  final _checkInController = TextEditingController(text: '14:00');
  final _checkOutController = TextEditingController(text: '11:00');

  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController(text: "Cox's Bazar");
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _virtualTourController = TextEditingController();

  bool _isNegotiable = false;
  bool _bookingEnabled = true;
  bool _reception24h = true;
  bool _freeBreakfast = false;
  bool _childrenAllowed = true;
  bool _petsAllowed = false;

  List<String> _amenities = ['Free WiFi', 'Air Conditioning'];
  List<String> _rules = [];
  List<String> _nearbyPlaces = [];

  XFile? _featuredImage;
  final List<XFile> _galleryImages = [];
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authControllerProvider).user;
    if (user != null && !user.isGuest) {
      _phoneController.text = user.phone ?? '';
      _emailController.text = user.email;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _titleController,
      _descriptionController,
      _priceController,
      _originalPriceController,
      _securityDepositController,
      _extraGuestPriceController,
      _maxGuestsController,
      _bedCountController,
      _checkInController,
      _checkOutController,
      _addressController,
      _areaController,
      _cityController,
      _stateController,
      _zipController,
      _phoneController,
      _emailController,
      _videoUrlController,
      _virtualTourController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final payload = <String, dynamic>{
      'stayType': _stayType,
      'roomType': _roomType,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': ListingFormHelpers.parseNum(_priceController) ?? 0,
      if (ListingFormHelpers.parseNum(_originalPriceController) != null)
        'originalPrice': ListingFormHelpers.parseNum(_originalPriceController),
      'priceUnit': _priceUnit,
      'currency': 'BDT',
      if (ListingFormHelpers.parseNum(_securityDepositController) != null)
        'securityDeposit':
            ListingFormHelpers.parseNum(_securityDepositController),
      if (ListingFormHelpers.parseNum(_extraGuestPriceController) != null)
        'extraGuestPrice':
            ListingFormHelpers.parseNum(_extraGuestPriceController),
      'isNegotiable': _isNegotiable,
      'bookingEnabled': _bookingEnabled,
      'maxGuests': ListingFormHelpers.parseInt(_maxGuestsController) ?? 2,
      'bedCount': ListingFormHelpers.parseInt(_bedCountController) ?? 1,
      'checkInTime': _checkInController.text.trim().isNotEmpty
          ? _checkInController.text.trim()
          : '14:00',
      'checkOutTime': _checkOutController.text.trim().isNotEmpty
          ? _checkOutController.text.trim()
          : '11:00',
      'cancellationPolicy': _cancellationPolicy,
      'receptionAvailable24Hours': _reception24h,
      'freeBreakfast': _freeBreakfast,
      'childrenAllowed': _childrenAllowed,
      'petsAllowed': _petsAllowed,
      'location': ListingFormHelpers.buildLocationPayload(
        address: _addressController.text,
        area: _areaController.text,
        city: _cityController.text,
        stateOrDistrict: _stateController.text,
        zipCode: _zipController.text,
      ),
      'contactPhone': _phoneController.text.trim(),
      if (_emailController.text.trim().isNotEmpty)
        'contactEmail': _emailController.text.trim(),
      if (_videoUrlController.text.trim().isNotEmpty)
        'videoUrl': _videoUrlController.text.trim(),
      if (_virtualTourController.text.trim().isNotEmpty)
        'virtualTourUrl': _virtualTourController.text.trim(),
      'amenities': _amenities,
      if (_rules.isNotEmpty) 'rules': _rules,
      if (_nearbyPlaces.isNotEmpty) 'nearbyPlaces': _nearbyPlaces,
    };

    await ListingFormHelpers.executeSubmit(
      context,
      formKey: _formKey,
      setSubmitting: (v) => setState(() => _isSubmitting = v),
      action: () => ref.read(listingRepositoryProvider).createStay(
            payload,
            featuredImagePath: _featuredImage?.path,
            galleryImagePaths: _galleryImages.map((e) => e.path).toList(),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final l10n = AppLocalizations.of(context);
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l10n?.createStayTitle ?? 'List a Stay / Hotel',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textColor,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
            children: [
              ListingImagesSection(
                featuredImage: _featuredImage,
                galleryImages: _galleryImages,
                onPickFeatured: () async {
                  final picked =
                      await ListingFormHelpers.showCoverPhotoSheet(context);
                  if (picked != null && mounted) {
                    setState(() => _featuredImage = picked);
                  }
                },
                onRemoveFeatured: () => setState(() => _featuredImage = null),
                onPickGallery: () async {
                  final picked =
                      await ListingFormHelpers.picker.pickMultiImage(
                    maxWidth: 1920,
                    maxHeight: 1200,
                    imageQuality: 85,
                  );
                  if (picked.isNotEmpty && mounted) {
                    setState(() {
                      _galleryImages.addAll(
                        picked.take(15 - _galleryImages.length),
                      );
                    });
                  }
                },
                onRemoveGalleryAt: (i) =>
                    setState(() => _galleryImages.removeAt(i)),
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.stayCategorySection ?? 'Stay Type & Details',
                icon: Icons.hotel_rounded,
                children: [
                  ListingEnumSelector<String>(
                    label: l10n?.stayCategoryLabel ?? 'Stay Category',
                    isRequired: true,
                    selectedValue: _stayType,
                    options: [
                      ListingEnumOption('HOTEL', l10n?.optHotel ?? 'Hotel'),
                      ListingEnumOption('RESORT', l10n?.optResort ?? 'Resort'),
                      ListingEnumOption('GUEST_HOUSE',
                          l10n?.optGuestHouse ?? 'Guest House'),
                      ListingEnumOption('HOLIDAY_HOME',
                          l10n?.optHolidayHome ?? 'Holiday Home'),
                      ListingEnumOption('SERVICED_APARTMENT',
                          l10n?.optServicedApartment ?? 'Serviced Apartment'),
                    ],
                    onSelected: (v) => setState(() => _stayType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.roomTypeLabel ?? 'Room Type',
                    isRequired: true,
                    selectedValue: _roomType,
                    options: [
                      ListingEnumOption('SINGLE', l10n?.optSingle ?? 'Single'),
                      ListingEnumOption('DOUBLE', l10n?.optDouble ?? 'Double'),
                      ListingEnumOption('SUITE', l10n?.optSuite ?? 'Suite'),
                      ListingEnumOption('DELUXE', l10n?.optDeluxe ?? 'Deluxe'),
                      ListingEnumOption('VILLA', l10n?.optVilla ?? 'Villa'),
                    ],
                    onSelected: (v) => setState(() => _roomType = v),
                  ),
                  ListingTextField(
                    controller: _titleController,
                    label: l10n?.stayTitleLabel ?? 'Stay Title',
                    hint: l10n?.stayTitleHint ??
                        'Ocean View Deluxe Suite at Sea Breeze Resort',
                    isRequired: true,
                    validator: (v) => ListingFormHelpers.requiredMin(
                      v,
                      l10n?.titleValidationField ?? 'Title',
                      5,
                      l10n: l10n,
                    ),
                  ),
                  ListingTextField(
                    controller: _descriptionController,
                    label: l10n?.descriptionLabel ?? 'Description',
                    hint: l10n?.stayDescHint ??
                        'Describe the room, view, dining, and hospitality...',
                    maxLines: 4,
                    isRequired: true,
                    validator: (v) => ListingFormHelpers.requiredMin(
                      v,
                      l10n?.descriptionLabel ?? 'Description',
                      10,
                      l10n: l10n,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.ratesPolicySection ?? 'Rates & Booking Policy',
                icon: Icons.payments_outlined,
                children: [
                  ListingEnumSelector<String>(
                    label: l10n?.pricingUnitLabel ?? 'Pricing Unit',
                    selectedValue: _priceUnit,
                    options: [
                      ListingEnumOption(
                          'PER_NIGHT', l10n?.optPerNight ?? 'Per Night'),
                      ListingEnumOption(
                          'PER_DAY', l10n?.optPerDay ?? 'Per Day'),
                      ListingEnumOption(
                          'PER_MONTH', l10n?.optPerMonth ?? 'Per Month'),
                    ],
                    onSelected: (v) => setState(() => _priceUnit = v),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _priceController,
                          label: l10n?.rateLabel ?? 'Rate (৳)',
                          hint: '4500',
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                            v,
                            l10n?.rateLabel ?? 'Rate',
                            l10n: l10n,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _originalPriceController,
                          label: l10n?.originalPriceLabel ?? 'Original Price',
                          hint: '5500',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _extraGuestPriceController,
                          label:
                              l10n?.extraGuestFeeLabel ?? 'Extra Guest Fee',
                          hint: '800',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _securityDepositController,
                          label:
                              l10n?.securityDepositLabel ?? 'Security Deposit',
                          hint: '2000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingEnumSelector<String>(
                    label:
                        l10n?.cancellationPolicyLabel ?? 'Cancellation Policy',
                    selectedValue: _cancellationPolicy,
                    options: [
                      ListingEnumOption(
                          'FLEXIBLE', l10n?.optFlexible ?? 'Flexible'),
                      ListingEnumOption(
                          'MODERATE', l10n?.optModerate ?? 'Moderate'),
                      ListingEnumOption('STRICT', l10n?.optStrict ?? 'Strict'),
                    ],
                    onSelected: (v) => setState(() => _cancellationPolicy = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.instantBookingEnabledLabel ??
                        'Instant Booking Enabled',
                    value: _bookingEnabled,
                    onChanged: (v) => setState(() => _bookingEnabled = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.priceNegotiableLabel ?? 'Price Negotiable',
                    value: _isNegotiable,
                    onChanged: (v) => setState(() => _isNegotiable = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.guestCapacityTimingSection ??
                    'Guest Capacity & Timing',
                icon: Icons.king_bed_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _maxGuestsController,
                          label: l10n?.maxGuestsLabel ?? 'Max Guests',
                          hint: '2',
                          keyboardType: TextInputType.number,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                            v,
                            l10n?.maxGuestsLabel ?? 'Max Guests',
                            min: 1,
                            l10n: l10n,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _bedCountController,
                          label: l10n?.bedCountLabel ?? 'Bed Count',
                          hint: '1',
                          keyboardType: TextInputType.number,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                            v,
                            l10n?.bedCountLabel ?? 'Bed Count',
                            min: 1,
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
                          controller: _checkInController,
                          label: l10n?.checkInTimeLabel ?? 'Check-In Time',
                          hint: '14:00',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _checkOutController,
                          label: l10n?.checkOutTimeLabel ?? 'Check-Out Time',
                          hint: '11:00',
                        ),
                      ),
                    ],
                  ),
                  ListingSwitchTile(
                    title: l10n?.reception24hLabel ?? '24/7 Reception Desk',
                    value: _reception24h,
                    onChanged: (v) => setState(() => _reception24h = v),
                  ),
                  ListingSwitchTile(
                    title:
                        l10n?.freeBreakfastLabel ?? 'Complimentary Breakfast',
                    value: _freeBreakfast,
                    onChanged: (v) => setState(() => _freeBreakfast = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.childrenAllowedLabel ?? 'Children Allowed',
                    value: _childrenAllowed,
                    onChanged: (v) => setState(() => _childrenAllowed = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.petsAllowedLabel ?? 'Pets Allowed',
                    value: _petsAllowed,
                    onChanged: (v) => setState(() => _petsAllowed = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildLocationSection(
                context,
                addressController: _addressController,
                areaController: _areaController,
                cityController: _cityController,
                stateOrDistrictController: _stateController,
                zipController: _zipController,
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildContactSection(
                context,
                phoneController: _phoneController,
                emailController: _emailController,
                videoUrlController: _videoUrlController,
                virtualTourController: _virtualTourController,
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.amenitiesRulesNearbySection ??
                    'Amenities, Rules & Nearby',
                icon: Icons.checklist_rounded,
                children: [
                  ListingTagsSelector(
                    label: l10n?.amenitiesLabel ?? 'Amenities',
                    presets: const [
                      'Free WiFi',
                      'Air Conditioning',
                      'Swimming Pool',
                      'Room Service',
                      'Parking',
                      'Spa',
                      'Sea View',
                    ],
                    selectedTags: _amenities,
                    onChanged: (list) => setState(() => _amenities = list),
                  ),
                  ListingTagsSelector(
                    label: l10n?.stayRulesLabel ?? 'Stay Rules',
                    presets: const [
                      'NID / Passport Required at Check-in',
                      'No Smoking Indoors',
                      'Quiet Hours After 10 PM',
                    ],
                    selectedTags: _rules,
                    onChanged: (list) => setState(() => _rules = list),
                  ),
                  ListingTagsSelector(
                    label:
                        l10n?.nearbyAttractionsLabel ?? 'Nearby Attractions',
                    presets: const [
                      'Beach',
                      'Airport',
                      'Main Market',
                      'Park',
                    ],
                    selectedTags: _nearbyPlaces,
                    onChanged: (list) => setState(() => _nearbyPlaces = list),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              ListingSubmitButton(
                label: l10n?.submitListing ?? 'Publish Listing',
                isSubmitting: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
