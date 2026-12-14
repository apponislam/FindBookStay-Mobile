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

/// Create Form for Sports Turfs (`POST /api/v1/turfs`) matching `turf.validation.ts` & `turf.interface.ts`.
class CreateTurfScreen extends ConsumerStatefulWidget {
  const CreateTurfScreen({super.key});

  @override
  ConsumerState<CreateTurfScreen> createState() => _CreateTurfScreenState();
}

class _CreateTurfScreenState extends ConsumerState<CreateTurfScreen> {
  final _formKey = GlobalKey<FormState>();

  String _sportType = 'FOOTBALL';
  String _turfSize = '5_A_SIDE';
  String _surfaceType = 'ARTIFICIAL_GRASS';
  String _priceUnit = 'PER_HOUR';

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _securityDepositController = TextEditingController();
  final _slotDurationController = TextEditingController(text: '60');
  final _minBookingController = TextEditingController(text: '60');
  final _maxBookingController = TextEditingController(text: '180');
  final _bufferMinutesController = TextEditingController(text: '10');
  final _capacityController = TextEditingController(text: '14');

  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController(text: 'Dhaka');
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();

  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _virtualTourController = TextEditingController();

  bool _isNegotiable = false;
  bool _bookingEnabled = true;
  bool _hasFloodlights = true;
  bool _equipmentRentalAvailable = false;
  bool _equipmentIncluded = false;
  bool _changingRoomAvailable = true;
  bool _showerAvailable = false;
  bool _parkingAvailable = true;

  List<String> _amenities = ['Floodlights', 'Drinking Water', 'Changing Room'];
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
      _slotDurationController,
      _minBookingController,
      _maxBookingController,
      _bufferMinutesController,
      _capacityController,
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
      'sportType': _sportType,
      'turfSize': _turfSize,
      'surfaceType': _surfaceType,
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
      'isNegotiable': _isNegotiable,
      'bookingEnabled': _bookingEnabled,
      'hasFloodlights': _hasFloodlights,
      'slotDurationMinutes':
          ListingFormHelpers.parseInt(_slotDurationController) ?? 60,
      'minimumBookingMinutes':
          ListingFormHelpers.parseInt(_minBookingController) ?? 60,
      if (ListingFormHelpers.parseInt(_maxBookingController) != null)
        'maximumBookingMinutes':
            ListingFormHelpers.parseInt(_maxBookingController),
      if (ListingFormHelpers.parseInt(_bufferMinutesController) != null)
        'bufferMinutes':
            ListingFormHelpers.parseInt(_bufferMinutesController),
      if (ListingFormHelpers.parseInt(_capacityController) != null)
        'capacity': ListingFormHelpers.parseInt(_capacityController),
      'equipmentRentalAvailable': _equipmentRentalAvailable,
      'equipmentIncluded': _equipmentIncluded,
      'changingRoomAvailable': _changingRoomAvailable,
      'showerAvailable': _showerAvailable,
      'parkingAvailable': _parkingAvailable,
      'operatingSchedule': const [
        {
          'day': 'FRIDAY',
          'isOpen': true,
          'timeSlots': [
            {'startTime': '06:00', 'endTime': '23:30'}
          ],
        }
      ],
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
      action: () => ref.read(listingRepositoryProvider).createTurf(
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
          l10n?.createTurfTitle ?? 'List a Sports Turf',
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
                title: 'Turf Specifications',
                icon: Icons.sports_soccer_rounded,
                children: [
                  ListingEnumSelector<String>(
                    label: 'Sport Type',
                    isRequired: true,
                    selectedValue: _sportType,
                    options: const [
                      ListingEnumOption('FOOTBALL', 'Football'),
                      ListingEnumOption('CRICKET', 'Cricket'),
                      ListingEnumOption('BADMINTON', 'Badminton'),
                      ListingEnumOption('BASKETBALL', 'Basketball'),
                      ListingEnumOption('MULTI_SPORT', 'Multi-Sport'),
                    ],
                    onSelected: (v) => setState(() => _sportType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: 'Turf Size',
                    isRequired: true,
                    selectedValue: _turfSize,
                    options: const [
                      ListingEnumOption('5_A_SIDE', '5-a-side'),
                      ListingEnumOption('7_A_SIDE', '7-a-side'),
                      ListingEnumOption('11_A_SIDE', '11-a-side'),
                      ListingEnumOption('FULL_GROUND', 'Full Ground'),
                      ListingEnumOption('SINGLE_COURT', 'Single Court'),
                    ],
                    onSelected: (v) => setState(() => _turfSize = v),
                  ),
                  ListingEnumSelector<String>(
                    label: 'Surface Type',
                    isRequired: true,
                    selectedValue: _surfaceType,
                    options: const [
                      ListingEnumOption('ARTIFICIAL_GRASS', 'Artificial Grass'),
                      ListingEnumOption('NATURAL_GRASS', 'Natural Grass'),
                      ListingEnumOption('WOODEN', 'Wooden'),
                      ListingEnumOption('SYNTHETIC', 'Synthetic'),
                      ListingEnumOption('CLAY', 'Clay'),
                    ],
                    onSelected: (v) => setState(() => _surfaceType = v),
                  ),
                  ListingTextField(
                    controller: _titleController,
                    label: 'Turf Name / Title',
                    hint: 'GreenField Rooftop FIFA Turf - Dhanmondi',
                    isRequired: true,
                    validator: (v) =>
                        ListingFormHelpers.requiredMin(v, 'Title', 5),
                  ),
                  ListingTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Describe pitch size, lighting, and venue rules...',
                    maxLines: 4,
                    isRequired: true,
                    validator: (v) =>
                        ListingFormHelpers.requiredMin(v, 'Description', 10),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: 'Pricing & Slot Rules',
                icon: Icons.schedule_rounded,
                children: [
                  ListingEnumSelector<String>(
                    label: 'Rate Unit',
                    selectedValue: _priceUnit,
                    options: const [
                      ListingEnumOption('PER_HOUR', 'Per Hour'),
                      ListingEnumOption('PER_DAY', 'Per Day'),
                    ],
                    onSelected: (v) => setState(() => _priceUnit = v),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _priceController,
                          label: 'Rate (৳)',
                          hint: '2500',
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                              v, 'Hourly Rate'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _originalPriceController,
                          label: 'Original Rate',
                          hint: '3000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _slotDurationController,
                          label: 'Slot Duration (Min)',
                          hint: '60',
                          keyboardType: TextInputType.number,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                              v, 'Slot Duration',
                              min: 15),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _minBookingController,
                          label: 'Min Booking (Min)',
                          hint: '60',
                          keyboardType: TextInputType.number,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                              v, 'Min Booking',
                              min: 15),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _maxBookingController,
                          label: 'Max Booking (Min)',
                          hint: '180',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _capacityController,
                          label: 'Players Capacity',
                          hint: '14',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _bufferMinutesController,
                          label: 'Buffer (Min)',
                          hint: '10',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _securityDepositController,
                          label: 'Security Deposit',
                          hint: '500',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingSwitchTile(
                    title: 'Floodlights Available',
                    value: _hasFloodlights,
                    onChanged: (v) => setState(() => _hasFloodlights = v),
                  ),
                  ListingSwitchTile(
                    title: 'Online Slot Booking Enabled',
                    value: _bookingEnabled,
                    onChanged: (v) => setState(() => _bookingEnabled = v),
                  ),
                  ListingSwitchTile(
                    title: 'Equipment Rental Available',
                    value: _equipmentRentalAvailable,
                    onChanged: (v) =>
                        setState(() => _equipmentRentalAvailable = v),
                  ),
                  ListingSwitchTile(
                    title: 'Equipment Included (Balls/Bibs)',
                    value: _equipmentIncluded,
                    onChanged: (v) => setState(() => _equipmentIncluded = v),
                  ),
                  ListingSwitchTile(
                    title: 'Changing Room Available',
                    value: _changingRoomAvailable,
                    onChanged: (v) =>
                        setState(() => _changingRoomAvailable = v),
                  ),
                  ListingSwitchTile(
                    title: 'Shower Facilities',
                    value: _showerAvailable,
                    onChanged: (v) => setState(() => _showerAvailable = v),
                  ),
                  ListingSwitchTile(
                    title: 'Parking Available',
                    value: _parkingAvailable,
                    onChanged: (v) => setState(() => _parkingAvailable = v),
                  ),
                  ListingSwitchTile(
                    title: 'Price Negotiable',
                    value: _isNegotiable,
                    onChanged: (v) => setState(() => _isNegotiable = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildLocationSection(
                addressController: _addressController,
                areaController: _areaController,
                cityController: _cityController,
                stateOrDistrictController: _stateController,
                zipController: _zipController,
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildContactSection(
                phoneController: _phoneController,
                emailController: _emailController,
                videoUrlController: _videoUrlController,
                virtualTourController: _virtualTourController,
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: 'Amenities, Rules & Nearby',
                icon: Icons.checklist_rounded,
                children: [
                  ListingTagsSelector(
                    label: 'Venue Amenities',
                    presets: const [
                      'Floodlights',
                      'Changing Room',
                      'Drinking Water',
                      'Locker',
                      'First Aid',
                      'Gallery Seating',
                      'Refreshments',
                    ],
                    selectedTags: _amenities,
                    onChanged: (list) => setState(() => _amenities = list),
                  ),
                  ListingTagsSelector(
                    label: 'Pitch Rules',
                    presets: const [
                      'Turf Boots / Sneakers Only (No Metal Studs)',
                      'Arrive 10 Minutes Early',
                      'No Smoking on Pitch',
                    ],
                    selectedTags: _rules,
                    onChanged: (list) => setState(() => _rules = list),
                  ),
                  ListingTagsSelector(
                    label: 'Nearby Landmarks',
                    presets: const ['Main Road', 'Bus Stop', 'Metro'],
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
