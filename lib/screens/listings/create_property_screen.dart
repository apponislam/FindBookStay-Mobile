import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/utils/app_formatters.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/listings/presentation/providers/listing_providers.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/listing_form_base.dart';
import 'widgets/listing_form_widgets.dart';

/// Create Form for Properties (`POST /api/v1/properties`) matching `property.validation.ts`.
class CreatePropertyScreen extends ConsumerStatefulWidget {
  const CreatePropertyScreen({super.key});

  @override
  ConsumerState<CreatePropertyScreen> createState() =>
      _CreatePropertyScreenState();
}

class _CreatePropertyScreenState extends ConsumerState<CreatePropertyScreen> {
  final _formKey = GlobalKey<FormState>();

  String _propertyType = 'APARTMENT';
  String _ownershipType = 'FREEHOLD';
  String _completionStatus = 'READY';
  String _priceUnit = 'TOTAL';

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _securityDepositController = TextEditingController();

  final _flatSizeController = TextEditingController();
  final _landAreaController = TextEditingController();
  final _bedroomsController = TextEditingController(text: '3');
  final _bathroomsController = TextEditingController(text: '3');
  final _balconiesController = TextEditingController(text: '2');
  final _parkingSpacesController = TextEditingController(text: '1');
  final _facingDirectionController = TextEditingController();
  final _roadWidthController = TextEditingController();
  final _developerNameController = TextEditingController();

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
  bool _bookingEnabled = false;
  bool _registeredDeedReady = true;
  DateTime? _handoverDate;

  List<String> _amenities = ['Lift', 'Parking', 'Security Guard'];
  final List<String> _rules = [];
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
      _flatSizeController,
      _landAreaController,
      _bedroomsController,
      _bathroomsController,
      _balconiesController,
      _parkingSpacesController,
      _facingDirectionController,
      _roadWidthController,
      _developerNameController,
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

  Future<void> _pickHandoverDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _handoverDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() => _handoverDate = picked);
    }
  }

  Future<void> _submit() async {
    final payload = <String, dynamic>{
      'propertyType': _propertyType,
      'ownershipType': _ownershipType,
      'completionStatus': _completionStatus,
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
      'registeredDeedReady': _registeredDeedReady,
      if (ListingFormHelpers.parseNum(_flatSizeController) != null)
        'flatSizeSqFt': ListingFormHelpers.parseNum(_flatSizeController),
      if (ListingFormHelpers.parseNum(_landAreaController) != null)
        'landAreaSqFt': ListingFormHelpers.parseNum(_landAreaController),
      if (ListingFormHelpers.parseInt(_bedroomsController) != null)
        'bedrooms': ListingFormHelpers.parseInt(_bedroomsController),
      if (ListingFormHelpers.parseInt(_bathroomsController) != null)
        'bathrooms': ListingFormHelpers.parseInt(_bathroomsController),
      if (ListingFormHelpers.parseInt(_balconiesController) != null)
        'balconies': ListingFormHelpers.parseInt(_balconiesController),
      if (ListingFormHelpers.parseInt(_parkingSpacesController) != null)
        'parkingSpaces':
            ListingFormHelpers.parseInt(_parkingSpacesController),
      if (_facingDirectionController.text.trim().isNotEmpty)
        'facingDirection': _facingDirectionController.text.trim(),
      if (ListingFormHelpers.parseNum(_roadWidthController) != null)
        'roadWidth': ListingFormHelpers.parseNum(_roadWidthController),
      if (_developerNameController.text.trim().isNotEmpty)
        'developerName': _developerNameController.text.trim(),
      if (_handoverDate != null)
        'handoverDate': _handoverDate!.toUtc().toIso8601String(),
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
      action: () => ref.read(listingRepositoryProvider).createProperty(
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
          l10n?.createPropertyTitle ?? 'List a Property',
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
                title: l10n?.propertyTypeStatusSection ??
                    'Property Type & Status',
                icon: Icons.real_estate_agent_rounded,
                children: [
                  ListingEnumSelector<String>(
                    label: l10n?.propertyTypeLabel ?? 'Property Type',
                    isRequired: true,
                    selectedValue: _propertyType,
                    options: [
                      ListingEnumOption(
                          'APARTMENT', l10n?.optApartment ?? 'Apartment'),
                      ListingEnumOption('DUPLEX', l10n?.optDuplex ?? 'Duplex'),
                      ListingEnumOption(
                          'BUILDING', l10n?.optBuilding ?? 'Building'),
                      ListingEnumOption('RESIDENTIAL_PLOT',
                          l10n?.optResidentialPlot ?? 'Residential Plot'),
                      ListingEnumOption('COMMERCIAL_SPACE',
                          l10n?.optCommercial ?? 'Commercial'),
                    ],
                    onSelected: (v) => setState(() => _propertyType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.ownershipTypeLabel ?? 'Ownership Type',
                    selectedValue: _ownershipType,
                    options: [
                      ListingEnumOption(
                          'FREEHOLD', l10n?.optFreehold ?? 'Freehold'),
                      ListingEnumOption(
                          'LEASEHOLD', l10n?.optLeasehold ?? 'Leasehold'),
                    ],
                    onSelected: (v) => setState(() => _ownershipType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.completionStatusLabel ?? 'Completion Status',
                    selectedValue: _completionStatus,
                    options: [
                      ListingEnumOption('READY', l10n?.optReady ?? 'Ready'),
                      ListingEnumOption('UNDER_CONSTRUCTION',
                          l10n?.optUnderConstruction ?? 'Under Construction'),
                      ListingEnumOption(
                          'UPCOMING', l10n?.optUpcoming ?? 'Upcoming'),
                    ],
                    onSelected: (v) => setState(() => _completionStatus = v),
                  ),
                  ListingTextField(
                    controller: _titleController,
                    label: l10n?.propertyTitleLabel ?? 'Property Title',
                    hint: l10n?.propertyTitleHint ??
                        '1850 Sq Ft South-Facing Luxury Flat in Bashundhara',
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
                    hint: l10n?.propertyDescHint ??
                        'Describe construction quality, documents, and area...',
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
                title: l10n?.pricingFinancialsSection ??
                    'Pricing & Financials (BDT)',
                icon: Icons.payments_outlined,
                children: [
                  ListingEnumSelector<String>(
                    label: l10n?.priceUnitLabel ?? 'Price Unit',
                    selectedValue: _priceUnit,
                    options: [
                      ListingEnumOption(
                          'TOTAL', l10n?.optTotalPrice ?? 'Total Price'),
                      ListingEnumOption('PER_MONTH',
                          l10n?.optPerMonthInstallment ?? 'Per Month (Installment)'),
                    ],
                    onSelected: (v) => setState(() => _priceUnit = v),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _priceController,
                          label: l10n?.askingPriceLabel ?? 'Asking Price (৳)',
                          hint: '12500000',
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                            v,
                            l10n?.askingPriceLabel ?? 'Price',
                            l10n: l10n,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _originalPriceController,
                          label: l10n?.originalPriceLabel ?? 'Original Price',
                          hint: '13500000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingTextField(
                    controller: _securityDepositController,
                    label: l10n?.tokenMoneyOptionalLabel ??
                        'Booking / Token Money (Optional)',
                    hint: '500000',
                    keyboardType: TextInputType.number,
                  ),
                  ListingSwitchTile(
                    title: l10n?.registeredDeedReadyLabel ??
                        'Registered Deed Ready',
                    value: _registeredDeedReady,
                    onChanged: (v) => setState(() => _registeredDeedReady = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.priceNegotiableLabel ?? 'Price Negotiable',
                    value: _isNegotiable,
                    onChanged: (v) => setState(() => _isNegotiable = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.allowSiteVisitBookingLabel ??
                        'Allow Site-Visit / Booking Requests',
                    value: _bookingEnabled,
                    onChanged: (v) => setState(() => _bookingEnabled = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.dimensionsDeveloperSection ??
                    'Dimensions & Developer',
                icon: Icons.straighten_rounded,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _flatSizeController,
                          label: l10n?.flatSizeSqFtLabel ?? 'Flat Size (Sq Ft)',
                          hint: '1850',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _landAreaController,
                          label: l10n?.landAreaSqFtLabel ?? 'Land Area (Sq Ft)',
                          hint: '3600',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _bedroomsController,
                          label: l10n?.bedroomsLabel ?? 'Bedrooms',
                          hint: '3',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _bathroomsController,
                          label: l10n?.bathroomsLabel ?? 'Bathrooms',
                          hint: '3',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _balconiesController,
                          label: l10n?.balconiesLabel ?? 'Balconies',
                          hint: '2',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _parkingSpacesController,
                          label:
                              l10n?.parkingSpacesLabel ?? 'Parking Spaces',
                          hint: '1',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _facingDirectionController,
                          label:
                              l10n?.facingDirectionLabel ?? 'Facing Direction',
                          hint: l10n?.southHint ?? 'South',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _roadWidthController,
                          label: l10n?.roadWidthFtLabel ?? 'Road Width (ft)',
                          hint: '25',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingTextField(
                    controller: _developerNameController,
                    label: l10n?.developerNameOptionalLabel ??
                        'Developer Name (Optional)',
                    hint: l10n?.developerNameHint ??
                        'FindBookStay Builders Ltd.',
                  ),
                  GestureDetector(
                    onTap: _pickHandoverDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              isDark ? AppColors.darkBorder : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: isDark ? AppColors.accent : AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _handoverDate != null
                                  ? (l10n?.handoverDateWithDate(
                                          AppFormatters.formatDate(
                                              _handoverDate!)) ??
                                      'Handover Date: ${AppFormatters.formatDate(_handoverDate!)}')
                                  : (l10n?.handoverDateOptional ??
                                      'Handover Date (Optional)'),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                title: l10n?.amenitiesNearbySection ?? 'Amenities & Nearby',
                icon: Icons.checklist_rounded,
                children: [
                  ListingTagsSelector(
                    label: l10n?.buildingAmenitiesLabel ??
                        'Building & Property Amenities',
                    presets: const [
                      'Lift',
                      'Generator Backup',
                      'Parking',
                      'Security Guard',
                      'CCTV',
                      'Rooftop Access',
                      'Community Hall',
                      'Fire Safety',
                    ],
                    selectedTags: _amenities,
                    onChanged: (list) => setState(() => _amenities = list),
                  ),
                  ListingTagsSelector(
                    label: l10n?.nearbyLandmarksLabel ?? 'Nearby Landmarks',
                    presets: const [
                      'School / University',
                      'Hospital',
                      'Metro Station',
                      'Shopping Mall',
                      'Mosque',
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
