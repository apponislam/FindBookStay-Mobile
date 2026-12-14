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

/// Create Form for Home Rentals (`POST /api/v1/homes`) matching `home.validation.ts`.
class CreateHomeScreen extends ConsumerStatefulWidget {
  const CreateHomeScreen({super.key});

  @override
  ConsumerState<CreateHomeScreen> createState() => _CreateHomeScreenState();
}

class _CreateHomeScreenState extends ConsumerState<CreateHomeScreen> {
  final _formKey = GlobalKey<FormState>();

  String _subCategory = 'FAMILY_FLAT';
  String _targetTenant = 'ANY';
  String _gasType = 'LINE_GAS';
  String _electricityType = 'PREPAID';
  String _parkingType = 'NONE';

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _serviceChargeController = TextEditingController();
  final _securityDepositController = TextEditingController();
  final _advanceMonthsController = TextEditingController();

  final _sizeSqFtController = TextEditingController();
  final _bedroomsController = TextEditingController(text: '2');
  final _bathroomsController = TextEditingController(text: '2');
  final _balconiesController = TextEditingController(text: '1');
  final _kitchenCountController = TextEditingController(text: '1');
  final _floorLevelController = TextEditingController();
  final _totalFloorsController = TextEditingController();
  final _totalSeatsController = TextEditingController();
  final _availableSeatsController = TextEditingController();

  final _minLeaseMonthsController = TextEditingController();
  final _noticePeriodMonthsController = TextEditingController();
  final _viewingTimeController = TextEditingController();

  final _addressController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController(text: 'Dhaka');
  final _districtController = TextEditingController(text: 'Dhaka');
  final _divisionController = TextEditingController();
  final _zipController = TextEditingController();

  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _emailController = TextEditingController();
  final _videoUrlController = TextEditingController();

  bool _isNegotiable = false;
  bool _isOwner = true;
  bool _isFurnished = false;
  bool _attachedBath = false;
  bool _hasLift = false;
  bool _hasGenerator = false;
  bool _hasCCTV = false;
  bool _hasSecurityGuard = false;
  bool _mealSystemAvailable = false;
  bool _petsAllowed = false;
  bool _smokingAllowed = false;
  bool _waterBillIncluded = false;
  bool _gasBillIncluded = false;
  bool _internetIncluded = false;

  DateTime? _availableFrom;
  List<String> _amenities = ['WiFi', 'Security Guard'];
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
      _serviceChargeController,
      _securityDepositController,
      _advanceMonthsController,
      _sizeSqFtController,
      _bedroomsController,
      _bathroomsController,
      _balconiesController,
      _kitchenCountController,
      _floorLevelController,
      _totalFloorsController,
      _totalSeatsController,
      _availableSeatsController,
      _minLeaseMonthsController,
      _noticePeriodMonthsController,
      _viewingTimeController,
      _addressController,
      _areaController,
      _cityController,
      _districtController,
      _divisionController,
      _zipController,
      _phoneController,
      _whatsappController,
      _emailController,
      _videoUrlController,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickAvailableFromDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _availableFrom ?? today,
      firstDate: today,
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _availableFrom = picked);
    }
  }

  Future<void> _submit() async {
    final payload = <String, dynamic>{
      'subCategory': _subCategory,
      'targetTenant': _targetTenant,
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': ListingFormHelpers.parseNum(_priceController) ?? 0,
      if (ListingFormHelpers.parseNum(_originalPriceController) != null)
        'originalPrice': ListingFormHelpers.parseNum(_originalPriceController),
      if (ListingFormHelpers.parseNum(_serviceChargeController) != null)
        'serviceCharge': ListingFormHelpers.parseNum(_serviceChargeController),
      if (ListingFormHelpers.parseNum(_securityDepositController) != null)
        'securityDeposit':
            ListingFormHelpers.parseNum(_securityDepositController),
      if (ListingFormHelpers.parseInt(_advanceMonthsController) != null)
        'advanceMonths': ListingFormHelpers.parseInt(_advanceMonthsController),
      'isNegotiable': _isNegotiable,
      'utilities': {
        'gasType': _gasType,
        'electricityType': _electricityType,
        'waterBillIncluded': _waterBillIncluded,
        'gasBillIncluded': _gasBillIncluded,
        'internetIncluded': _internetIncluded,
      },
      'location': ListingFormHelpers.buildLocationPayload(
        address: _addressController.text,
        area: _areaController.text,
        city: _cityController.text,
        stateOrDistrict: _districtController.text,
        division: _divisionController.text,
        zipCode: _zipController.text,
        useHomeDistrictDivision: true,
      ),
      'contactPhone': _phoneController.text.trim(),
      if (_whatsappController.text.trim().isNotEmpty)
        'contactWhatsApp': _whatsappController.text.trim(),
      if (_emailController.text.trim().isNotEmpty)
        'contactEmail': _emailController.text.trim(),
      if (_videoUrlController.text.trim().isNotEmpty)
        'videoUrl': _videoUrlController.text.trim(),
      if (ListingFormHelpers.parseNum(_sizeSqFtController) != null)
        'sizeSqFt': ListingFormHelpers.parseNum(_sizeSqFtController),
      'bedrooms': ListingFormHelpers.parseInt(_bedroomsController) ?? 1,
      'bathrooms': ListingFormHelpers.parseInt(_bathroomsController) ?? 1,
      if (ListingFormHelpers.parseInt(_balconiesController) != null)
        'balconies': ListingFormHelpers.parseInt(_balconiesController),
      if (ListingFormHelpers.parseInt(_kitchenCountController) != null)
        'kitchenCount': ListingFormHelpers.parseInt(_kitchenCountController),
      if (ListingFormHelpers.parseInt(_floorLevelController) != null)
        'floorLevel': ListingFormHelpers.parseInt(_floorLevelController),
      if (ListingFormHelpers.parseInt(_totalFloorsController) != null)
        'totalFloors': ListingFormHelpers.parseInt(_totalFloorsController),
      if (ListingFormHelpers.parseInt(_totalSeatsController) != null)
        'totalSeats': ListingFormHelpers.parseInt(_totalSeatsController),
      if (ListingFormHelpers.parseInt(_availableSeatsController) != null)
        'availableSeats': ListingFormHelpers.parseInt(_availableSeatsController),
      'isOwner': _isOwner,
      'isFurnished': _isFurnished,
      'attachedBath': _attachedBath,
      'hasLift': _hasLift,
      'hasGenerator': _hasGenerator,
      'parkingType': _parkingType,
      'hasCCTV': _hasCCTV,
      'hasSecurityGuard': _hasSecurityGuard,
      'mealSystemAvailable': _mealSystemAvailable,
      'petsAllowed': _petsAllowed,
      'smokingAllowed': _smokingAllowed,
      'amenities': _amenities,
      if (_rules.isNotEmpty) 'rules': _rules,
      if (_nearbyPlaces.isNotEmpty) 'nearbyPlaces': _nearbyPlaces,
      if (_availableFrom != null)
        'availableFrom': _availableFrom!.toUtc().toIso8601String(),
      if (ListingFormHelpers.parseInt(_minLeaseMonthsController) != null)
        'minimumLeaseMonths':
            ListingFormHelpers.parseInt(_minLeaseMonthsController),
      if (ListingFormHelpers.parseInt(_noticePeriodMonthsController) != null)
        'noticePeriodMonths':
            ListingFormHelpers.parseInt(_noticePeriodMonthsController),
      if (_viewingTimeController.text.trim().isNotEmpty)
        'preferredViewingTime': _viewingTimeController.text.trim(),
    };

    await ListingFormHelpers.executeSubmit(
      context,
      formKey: _formKey,
      setSubmitting: (v) => setState(() => _isSubmitting = v),
      action: () => ref.read(listingRepositoryProvider).createHome(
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
          l10n?.createHomeTitle ?? 'List a Home / Rental',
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
                title: l10n?.homeCategorySection ?? 'Rental Category & Details',
                icon: Icons.home_work_rounded,
                children: [
                  ListingEnumSelector<String>(
                    label: l10n?.spaceTypeLabel ?? 'Space Type',
                    isRequired: true,
                    selectedValue: _subCategory,
                    options: [
                      ListingEnumOption(
                          'FAMILY_FLAT', l10n?.optFamilyFlat ?? 'Family Flat'),
                      ListingEnumOption('BACHELOR_SEAT',
                          l10n?.optBachelorSeat ?? 'Bachelor Seat'),
                      ListingEnumOption(
                          'SINGLE_ROOM', l10n?.optSingleRoom ?? 'Single Room'),
                      ListingEnumOption('SUBLET', l10n?.optSublet ?? 'Sublet'),
                      ListingEnumOption(
                          'STUDIO_APARTMENT', l10n?.optStudio ?? 'Studio'),
                      ListingEnumOption('HOSTEL', l10n?.optHostel ?? 'Hostel'),
                    ],
                    onSelected: (v) => setState(() => _subCategory = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.preferredTenantLabel ?? 'Preferred Tenant',
                    selectedValue: _targetTenant,
                    options: [
                      ListingEnumOption('ANY', l10n?.optAnyone ?? 'Anyone'),
                      ListingEnumOption('FAMILY', l10n?.optFamily ?? 'Family'),
                      ListingEnumOption('BACHELOR_MALE',
                          l10n?.optBachelorMale ?? 'Bachelor (Male)'),
                      ListingEnumOption('BACHELOR_FEMALE',
                          l10n?.optBachelorFemale ?? 'Bachelor (Female)'),
                      ListingEnumOption(
                          'STUDENT', l10n?.optStudent ?? 'Student'),
                      ListingEnumOption(
                          'JOB_HOLDER', l10n?.optJobHolder ?? 'Job Holder'),
                    ],
                    onSelected: (v) => setState(() => _targetTenant = v),
                  ),
                  ListingTextField(
                    controller: _titleController,
                    label: l10n?.listingTitleLabel ?? 'Listing Title',
                    hint: l10n?.homeTitleHint ??
                        'Spacious 3 Bed Family Flat in Banani',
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
                    hint: l10n?.homeDescHint ??
                        'Describe the flat, surroundings, and highlights...',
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
                title: l10n?.monthlyRentChargesSection ??
                    'Monthly Rent & Charges (BDT)',
                icon: Icons.payments_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _priceController,
                          label: l10n?.monthlyRentLabel ?? 'Monthly Rent (৳)',
                          hint: '25000',
                          keyboardType: TextInputType.number,
                          isRequired: true,
                          validator: (v) => ListingFormHelpers.requiredNumber(
                            v,
                            l10n?.monthlyRentLabel ?? 'Monthly Rent',
                            l10n: l10n,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _originalPriceController,
                          label: l10n?.originalPriceLabel ?? 'Original Price',
                          hint: '28000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _serviceChargeController,
                          label: l10n?.serviceChargeLabel ?? 'Service Charge',
                          hint: '2500',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _securityDepositController,
                          label:
                              l10n?.securityDepositLabel ?? 'Security Deposit',
                          hint: '50000',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingTextField(
                    controller: _advanceMonthsController,
                    label: l10n?.advanceMonthsLabel ?? 'Advance Months',
                    hint: '2',
                    keyboardType: TextInputType.number,
                  ),
                  ListingSwitchTile(
                    title: l10n?.rentNegotiableLabel ?? 'Rent Negotiable',
                    value: _isNegotiable,
                    onChanged: (v) => setState(() => _isNegotiable = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.homeSpecsSection ?? 'Specifications & Facilities',
                icon: Icons.bed_outlined,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _bedroomsController,
                          label: l10n?.bedroomsLabel ?? 'Bedrooms',
                          hint: '2',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _bathroomsController,
                          label: l10n?.bathroomsLabel ?? 'Bathrooms',
                          hint: '2',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _sizeSqFtController,
                          label: l10n?.sizeSqFtLabel ?? 'Size (Sq Ft)',
                          hint: '1350',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _balconiesController,
                          label: l10n?.balconiesLabel ?? 'Balconies',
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
                          controller: _floorLevelController,
                          label: l10n?.floorLevelLabel ?? 'Floor Level',
                          hint: '4',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _totalFloorsController,
                          label: l10n?.totalFloorsLabel ?? 'Total Floors',
                          hint: '9',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  if (_subCategory == 'BACHELOR_SEAT' ||
                      _subCategory == 'HOSTEL')
                    Row(
                      children: [
                        Expanded(
                          child: ListingTextField(
                            controller: _totalSeatsController,
                            label: l10n?.totalSeatsLabel ?? 'Total Seats',
                            hint: '4',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ListingTextField(
                            controller: _availableSeatsController,
                            label:
                                l10n?.availableSeatsLabel ?? 'Available Seats',
                            hint: '2',
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                  ListingEnumSelector<String>(
                    label: l10n?.parkingLabel ?? 'Parking',
                    selectedValue: _parkingType,
                    options: [
                      ListingEnumOption('NONE', l10n?.optNone ?? 'None'),
                      ListingEnumOption('BIKE', l10n?.optBike ?? 'Bike'),
                      ListingEnumOption('CAR', l10n?.optCar ?? 'Car'),
                      ListingEnumOption(
                          'BOTH', l10n?.optBikeAndCar ?? 'Bike & Car'),
                    ],
                    onSelected: (v) => setState(() => _parkingType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.gasSupplyLabel ?? 'Gas Supply',
                    selectedValue: _gasType,
                    options: [
                      ListingEnumOption(
                          'LINE_GAS', l10n?.optLineGas ?? 'Line Gas'),
                      ListingEnumOption(
                          'CYLINDER', l10n?.optCylinder ?? 'Cylinder'),
                      ListingEnumOption('NONE', l10n?.optNone ?? 'None'),
                    ],
                    onSelected: (v) => setState(() => _gasType = v),
                  ),
                  ListingEnumSelector<String>(
                    label: l10n?.electricityMeterLabel ?? 'Electricity Meter',
                    selectedValue: _electricityType,
                    options: [
                      ListingEnumOption(
                          'PREPAID', l10n?.optPrepaid ?? 'Prepaid'),
                      ListingEnumOption(
                          'POSTPAID', l10n?.optPostpaid ?? 'Postpaid'),
                      ListingEnumOption(
                          'INCLUDED', l10n?.optIncluded ?? 'Included'),
                    ],
                    onSelected: (v) => setState(() => _electricityType = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.propertyOwnerLabel ?? 'Property Owner',
                    subtitle: l10n?.postingDirectlyAsOwner ??
                        'Posting directly as owner',
                    value: _isOwner,
                    onChanged: (v) => setState(() => _isOwner = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.furnishedLabel ?? 'Furnished',
                    value: _isFurnished,
                    onChanged: (v) => setState(() => _isFurnished = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.attachedBathLabel ?? 'Attached Bath',
                    value: _attachedBath,
                    onChanged: (v) => setState(() => _attachedBath = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.liftElevatorLabel ?? 'Lift / Elevator',
                    value: _hasLift,
                    onChanged: (v) => setState(() => _hasLift = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.generatorBackupLabel ?? 'Generator Backup',
                    value: _hasGenerator,
                    onChanged: (v) => setState(() => _hasGenerator = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.cctvSurveillanceLabel ?? 'CCTV Surveillance',
                    value: _hasCCTV,
                    onChanged: (v) => setState(() => _hasCCTV = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.securityGuardLabel ?? 'Security Guard',
                    value: _hasSecurityGuard,
                    onChanged: (v) => setState(() => _hasSecurityGuard = v),
                  ),
                  ListingSwitchTile(
                    title:
                        l10n?.mealSystemLabel ?? 'Meal System Available',
                    value: _mealSystemAvailable,
                    onChanged: (v) => setState(() => _mealSystemAvailable = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.waterBillIncludedLabel ?? 'Water Bill Included',
                    value: _waterBillIncluded,
                    onChanged: (v) => setState(() => _waterBillIncluded = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.gasBillIncludedLabel ?? 'Gas Bill Included',
                    value: _gasBillIncluded,
                    onChanged: (v) => setState(() => _gasBillIncluded = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.internetIncludedLabel ?? 'Internet Included',
                    value: _internetIncluded,
                    onChanged: (v) => setState(() => _internetIncluded = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.petsAllowedLabel ?? 'Pets Allowed',
                    value: _petsAllowed,
                    onChanged: (v) => setState(() => _petsAllowed = v),
                  ),
                  ListingSwitchTile(
                    title: l10n?.smokingAllowedLabel ?? 'Smoking Allowed',
                    value: _smokingAllowed,
                    onChanged: (v) => setState(() => _smokingAllowed = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingSectionCard(
                title: l10n?.leaseAvailabilitySection ?? 'Lease & Availability',
                icon: Icons.event_available_rounded,
                children: [
                  GestureDetector(
                    onTap: _pickAvailableFromDate,
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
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
                              _availableFrom != null
                                  ? (l10n?.availableFromWithDate(
                                          AppFormatters.formatDate(
                                              _availableFrom!)) ??
                                      'Available from: ${AppFormatters.formatDate(_availableFrom!)}')
                                  : (l10n?.availableFromOptional ??
                                      'Available From Date (Optional)'),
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
                  Row(
                    children: [
                      Expanded(
                        child: ListingTextField(
                          controller: _minLeaseMonthsController,
                          label: l10n?.minLeaseMonthsLabel ??
                              'Min Lease (Months)',
                          hint: '6',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ListingTextField(
                          controller: _noticePeriodMonthsController,
                          label: l10n?.noticePeriodMonthsLabel ??
                              'Notice Period (Months)',
                          hint: '1',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  ListingTextField(
                    controller: _viewingTimeController,
                    label: l10n?.preferredViewingTimeLabel ??
                        'Preferred Viewing Time',
                    hint:
                        l10n?.preferredViewingTimeHint ?? '4:00 PM - 7:00 PM',
                  ),
                ],
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildLocationSection(
                context,
                addressController: _addressController,
                areaController: _areaController,
                cityController: _cityController,
                stateOrDistrictController: _districtController,
                divisionController: _divisionController,
                zipController: _zipController,
                useHomeDistrictDivision: true,
              ),
              const SizedBox(height: 20),

              ListingFormHelpers.buildContactSection(
                context,
                phoneController: _phoneController,
                whatsappController: _whatsappController,
                emailController: _emailController,
                videoUrlController: _videoUrlController,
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
                      'WiFi',
                      'AC',
                      'Lift',
                      'Generator',
                      'Parking',
                      'Security Guard',
                      'CCTV',
                      'Fridge',
                    ],
                    selectedTags: _amenities,
                    onChanged: (list) => setState(() => _amenities = list),
                  ),
                  ListingTagsSelector(
                    label: l10n?.houseRulesLabel ?? 'House Rules',
                    presets: const [
                      'No Loud Music After 11 PM',
                      'ID Verification Required',
                      'Gate Closes at 11:30 PM',
                    ],
                    selectedTags: _rules,
                    onChanged: (list) => setState(() => _rules = list),
                  ),
                  ListingTagsSelector(
                    label: l10n?.nearbyPlacesLabel ?? 'Nearby Places',
                    presets: const [
                      'Metro Station',
                      'Bus Stand',
                      'University',
                      'Hospital',
                      'Market',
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
