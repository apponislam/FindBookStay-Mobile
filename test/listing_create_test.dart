import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:findbookstay/core/network/api_endpoints.dart';
import 'package:findbookstay/core/network/dio_client.dart';
import 'package:findbookstay/core/services/auth_service.dart';
import 'package:findbookstay/features/listings/data/datasources/listing_remote_datasource.dart';
import 'package:findbookstay/features/listings/data/repositories/listing_repository.dart';
import 'package:findbookstay/features/listings/domain/explore_listing_item.dart';
import 'package:findbookstay/features/listings/presentation/providers/listing_providers.dart';
import 'package:findbookstay/l10n/app_localizations.dart';
import 'package:findbookstay/screens/home/home_screen.dart';
import 'package:findbookstay/screens/home/tabs/explore_tab.dart';
import 'package:findbookstay/screens/home/widgets/category_showcase_card.dart';
import 'package:findbookstay/screens/home/widgets/explore_listing_card.dart';
import 'package:findbookstay/screens/listings/category_listings_screen.dart';
import 'package:findbookstay/screens/listings/create_home_screen.dart';
import 'package:findbookstay/screens/listings/create_property_screen.dart';
import 'package:findbookstay/screens/listings/create_stay_screen.dart';
import 'package:findbookstay/screens/listings/create_turf_screen.dart';
import 'package:findbookstay/screens/listings/widgets/listing_form_widgets.dart';

class _CapturedRequest {
  final String path;
  final dynamic data;

  _CapturedRequest(this.path, this.data);
}

class _FakeHttpClientAdapter implements HttpClientAdapter {
  final List<_CapturedRequest> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    requests.add(_CapturedRequest(options.path, options.data));
    return ResponseBody.fromString(
      jsonEncode({
        'success': true,
        'data': {'_id': 'listing_123', 'title': 'Created Listing'},
      }),
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _RecordedSubmission {
  final String type;
  final Map<String, dynamic> payload;
  final String? featuredImagePath;
  final List<String> galleryImagePaths;

  _RecordedSubmission({
    required this.type,
    required this.payload,
    this.featuredImagePath,
    this.galleryImagePaths = const [],
  });
}

class _FakeListingRepository implements ListingRepository {
  final List<_RecordedSubmission> submissions = [];
  final List<ExploreListingItem> seededItems;

  _FakeListingRepository({this.seededItems = const []});

  @override
  Future<Map<String, dynamic>> createHome(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) async {
    submissions.add(_RecordedSubmission(
      type: 'home',
      payload: payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    ));
    return {'_id': 'home_1', ...payload};
  }

  @override
  Future<Map<String, dynamic>> createStay(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) async {
    submissions.add(_RecordedSubmission(
      type: 'stay',
      payload: payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    ));
    return {'_id': 'stay_1', ...payload};
  }

  @override
  Future<Map<String, dynamic>> createTurf(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) async {
    submissions.add(_RecordedSubmission(
      type: 'turf',
      payload: payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    ));
    return {'_id': 'turf_1', ...payload};
  }

  @override
  Future<Map<String, dynamic>> createProperty(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) async {
    submissions.add(_RecordedSubmission(
      type: 'property',
      payload: payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    ));
    return {'_id': 'property_1', ...payload};
  }

  @override
  Future<List<ExploreListingItem>> fetchExploreListings({
    int categoryIndex = 0,
    String? searchTerm,
    String? city,
    bool featuredOnly = false,
  }) async {
    return seededItems.where((item) {
      if (featuredOnly && !item.isFeatured) return false;
      if (categoryIndex == 1 && item.type != ExploreListingType.home) {
        return false;
      }
      if (categoryIndex == 2 && item.type != ExploreListingType.stay) {
        return false;
      }
      if (categoryIndex == 3 && item.type != ExploreListingType.turf) {
        return false;
      }
      if (categoryIndex == 4 && item.type != ExploreListingType.property) {
        return false;
      }
      if (city != null &&
          city.isNotEmpty &&
          item.city.toLowerCase() != city.toLowerCase()) {
        return false;
      }
      if (searchTerm != null && searchTerm.trim().isNotEmpty) {
        final q = searchTerm.trim().toLowerCase();
        if (!item.title.toLowerCase().contains(q) &&
            !item.area.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }
}

Widget _wrapWithApp(
  Widget child,
  _FakeListingRepository fakeRepo, {
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [
      listingRepositoryProvider.overrideWithValue(fakeRepo),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

Future<void> _enterListingField(
  WidgetTester tester,
  String label,
  String text,
) async {
  final fieldFinder = find.byWidgetPredicate(
    (w) => w is ListingTextField && w.label == label,
  );
  await tester.scrollUntilVisible(
    fieldFinder,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  final inputFinder = find.descendant(
    of: fieldFinder.first,
    matching: find.byType(TextFormField),
  );
  await tester.enterText(inputFinder, text);
  await tester.pump();
}

Future<void> _tapPublish(WidgetTester tester) async {
  final btnFinder = find.byType(ListingSubmitButton);
  await tester.scrollUntilVisible(
    btnFinder,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(btnFinder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ListingRemoteDataSourceImpl', () {
    test('sends flat JSON payloads to all 4 backend endpoints', () async {
      final adapter = _FakeHttpClientAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final dataSource = ListingRemoteDataSourceImpl(
        dioClient: DioClient(dio: dio),
      );

      final samplePayload = {
        'title': 'Test Listing Title',
        'price': 2500,
        'location': {'address': 'House 12', 'area': 'Banani', 'city': 'Dhaka'},
      };

      await dataSource.createHome(samplePayload);
      await dataSource.createStay(samplePayload);
      await dataSource.createTurf(samplePayload);
      await dataSource.createProperty(samplePayload);

      expect(adapter.requests.length, 4);
      expect(adapter.requests[0].path, ApiEndpoints.homes);
      expect(adapter.requests[1].path, ApiEndpoints.stays);
      expect(adapter.requests[2].path, ApiEndpoints.turfs);
      expect(adapter.requests[3].path, ApiEndpoints.properties);
      expect(adapter.requests[2].data, equals(samplePayload));
    });

    test('wraps structured payload in FormData data field when images attached',
        () async {
      final tempDir = Directory.systemTemp.createTempSync('fbs_listing_test');
      addTearDown(() {
        try {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        } catch (_) {}
      });

      final coverFile = File('${tempDir.path}/cover.jpg')
        ..writeAsBytesSync([1, 2, 3, 4]);
      final galleryFile = File('${tempDir.path}/gallery.jpg')
        ..writeAsBytesSync([5, 6, 7, 8]);

      final adapter = _FakeHttpClientAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
        ..httpClientAdapter = adapter;
      final dataSource = ListingRemoteDataSourceImpl(
        dioClient: DioClient(dio: dio),
      );

      final payload = {
        'sportType': 'FOOTBALL',
        'price': 2500,
        'hasFloodlights': true,
        'location': {'address': 'Road 4', 'area': 'Dhanmondi', 'city': 'Dhaka'},
      };

      await dataSource.createTurf(
        payload,
        featuredImagePath: coverFile.path,
        galleryImagePaths: [galleryFile.path],
      );

      expect(adapter.requests.length, 1);
      final body = adapter.requests.first.data;
      expect(body, isA<FormData>());
      final formData = body as FormData;
      final dataEntry =
          formData.fields.firstWhere((e) => e.key == 'data').value;
      expect(jsonDecode(dataEntry), equals(payload));
      expect(
        formData.files.where((e) => e.key == 'featuredImage').length,
        1,
      );
      expect(
        formData.files.where((e) => e.key == 'images').length,
        1,
      );
    });
  });

  group('Create Listing Forms Widget Tests', () {
    testWidgets('CreateHomeScreen blocks invalid empty submission',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeRepo = _FakeListingRepository();
      await tester.pumpWidget(_wrapWithApp(const CreateHomeScreen(), fakeRepo));
      await tester.pumpAndSettle();

      await _tapPublish(tester);
      expect(fakeRepo.submissions, isEmpty);
    });

    testWidgets('CreateHomeScreen publishes valid flat listing',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeRepo = _FakeListingRepository();
      await tester.pumpWidget(_wrapWithApp(const CreateHomeScreen(), fakeRepo));
      await tester.pumpAndSettle();

      await _enterListingField(
          tester, 'Listing Title', 'Spacious 3 Bed Flat in Banani');
      await _enterListingField(tester, 'Description',
          'South facing bright family apartment with lift and backup.');
      await _enterListingField(tester, 'Monthly Rent (৳)', '28000');
      await _enterListingField(tester, 'Street Address', 'House 12, Road 4');
      await _enterListingField(tester, 'Area / Neighborhood', 'Banani');
      await _enterListingField(tester, 'Contact Phone', '+8801712345678');

      await _tapPublish(tester);

      expect(fakeRepo.submissions.length, 1);
      final sub = fakeRepo.submissions.first;
      expect(sub.type, 'home');
      expect(sub.payload['subCategory'], 'FAMILY_FLAT');
      expect(sub.payload['price'], 28000);
      expect(sub.payload['bedrooms'], 2);
      expect(sub.payload['bathrooms'], 2);
      expect(sub.payload['contactPhone'], '+8801712345678');
      expect((sub.payload['location'] as Map)['area'], 'Banani');
    });

    testWidgets('CreateStayScreen publishes valid stay listing',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeRepo = _FakeListingRepository();
      await tester.pumpWidget(_wrapWithApp(const CreateStayScreen(), fakeRepo));
      await tester.pumpAndSettle();

      await _enterListingField(
          tester, 'Stay Title', 'Ocean View Deluxe Suite Coxs Bazar');
      await _enterListingField(tester, 'Description',
          'Beachfront deluxe room with complimentary breakfast and WiFi.');
      await _enterListingField(tester, 'Rate (৳)', '4500');
      await _enterListingField(tester, 'Street Address', 'Marine Drive 22');
      await _enterListingField(tester, 'Area / Neighborhood', 'Kolatoli');
      await _enterListingField(tester, 'Contact Phone', '+8801712345678');

      await _tapPublish(tester);

      expect(fakeRepo.submissions.length, 1);
      final sub = fakeRepo.submissions.first;
      expect(sub.type, 'stay');
      expect(sub.payload['stayType'], 'HOTEL');
      expect(sub.payload['roomType'], 'DELUXE');
      expect(sub.payload['priceUnit'], 'PER_NIGHT');
      expect(sub.payload['price'], 4500);
      expect(sub.payload['maxGuests'], 2);
      expect(sub.payload['bedCount'], 1);
    });

    testWidgets('CreateTurfScreen publishes valid turf listing',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeRepo = _FakeListingRepository();
      await tester.pumpWidget(_wrapWithApp(const CreateTurfScreen(), fakeRepo));
      await tester.pumpAndSettle();

      await _enterListingField(
          tester, 'Turf Name / Title', 'GreenField Rooftop FIFA Turf');
      await _enterListingField(tester, 'Description',
          'FIFA grade artificial grass 5v5 pitch with floodlights.');
      await _enterListingField(tester, 'Rate (৳)', '2500');
      await _enterListingField(tester, 'Street Address', 'Satmasjid Road 44');
      await _enterListingField(tester, 'Area / Neighborhood', 'Dhanmondi');
      await _enterListingField(tester, 'Contact Phone', '+8801712345678');

      await _tapPublish(tester);

      expect(fakeRepo.submissions.length, 1);
      final sub = fakeRepo.submissions.first;
      expect(sub.type, 'turf');
      expect(sub.payload['sportType'], 'FOOTBALL');
      expect(sub.payload['turfSize'], '5_A_SIDE');
      expect(sub.payload['surfaceType'], 'ARTIFICIAL_GRASS');
      expect(sub.payload['priceUnit'], 'PER_HOUR');
      expect(sub.payload['slotDurationMinutes'], 60);
      expect(sub.payload['hasFloodlights'], isTrue);
    });

    testWidgets('CreatePropertyScreen publishes valid property listing',
        (tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeRepo = _FakeListingRepository();
      await tester
          .pumpWidget(_wrapWithApp(const CreatePropertyScreen(), fakeRepo));
      await tester.pumpAndSettle();

      await _enterListingField(
          tester, 'Property Title', '1850 Sq Ft Luxury Flat Bashundhara');
      await _enterListingField(tester, 'Description',
          'South facing ready apartment with registered deed and parking.');
      await _enterListingField(tester, 'Asking Price (৳)', '12500000');
      await _enterListingField(tester, 'Street Address', 'Plot 18, Block D');
      await _enterListingField(
          tester, 'Area / Neighborhood', 'Bashundhara R/A');
      await _enterListingField(tester, 'Contact Phone', '+8801712345678');

      await _tapPublish(tester);

      expect(fakeRepo.submissions.length, 1);
      final sub = fakeRepo.submissions.first;
      expect(sub.type, 'property');
      expect(sub.payload['propertyType'], 'APARTMENT');
      expect(sub.payload['ownershipType'], 'FREEHOLD');
      expect(sub.payload['completionStatus'], 'READY');
      expect(sub.payload['priceUnit'], 'TOTAL');
      expect(sub.payload['price'], 12500000);
      expect(sub.payload['registeredDeedReady'], isTrue);
    });
  });

  testWidgets('Signed-in HomeScreen radial + actions open all 4 create screens',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeRepo = _FakeListingRepository();
    await tester.pumpWidget(_wrapWithApp(const HomeScreen(), fakeRepo));
    await tester.pumpAndSettle();

    // Sign in after initial AuthController.checkAuthStatus microtask completes
    await AuthService.instance.signIn(
      name: 'Host User',
      email: 'host@findbookstay.com',
    );
    await tester.pumpAndSettle();

    final targets = <String, Type>{
      'Rent': CreateHomeScreen,
      'Stays': CreateStayScreen,
      'Turfs': CreateTurfScreen,
      'Buy': CreatePropertyScreen,
    };

    for (final entry in targets.entries) {
      await tester.tap(find.byKey(const ValueKey('center_radial_menu_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.key));
      await tester.pumpAndSettle();
      expect(find.byType(entry.value), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Create screens render Bangla localization cleanly when bn active',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeRepo = _FakeListingRepository();
    const bn = Locale('bn');

    await tester.pumpWidget(
        _wrapWithApp(const CreateHomeScreen(), fakeRepo, locale: bn));
    await tester.pumpAndSettle();
    expect(find.text('বাসা / ভাড়া লিস্ট করুন'), findsOneWidget);
    expect(find.text('ছবি ও মিডিয়া'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(ListingSubmitButton),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('লিস্টিং প্রকাশ করুন'), findsOneWidget);

    await tester.pumpWidget(
        _wrapWithApp(const CreateStayScreen(), fakeRepo, locale: bn));
    await tester.pumpAndSettle();
    expect(find.text('হোটেল / স্টে লিস্ট করুন'), findsOneWidget);
    expect(find.text('স্টে-এর ধরন ও বিবরণ'), findsOneWidget);

    await tester.pumpWidget(
        _wrapWithApp(const CreateTurfScreen(), fakeRepo, locale: bn));
    await tester.pumpAndSettle();
    expect(find.text('স্পোর্টস টার্ফ লিস্ট করুন'), findsOneWidget);
    expect(find.text('টার্ফের বিবরণ'), findsOneWidget);

    await tester.pumpWidget(
        _wrapWithApp(const CreatePropertyScreen(), fakeRepo, locale: bn));
    await tester.pumpAndSettle();
    expect(find.text('প্রপার্টি লিস্ট করুন'), findsOneWidget);
    expect(find.text('প্রপার্টির ধরন ও অবস্থা'), findsOneWidget);
  });

  testWidgets(
      'Redesigned ExploreTab renders hero, Bento categories, live feed cards, and quick view sheet without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2.0; // 360dp compact width check
    addTearDown(tester.view.resetPhysicalSize);

    final seeded = [
      const ExploreListingItem(
        id: 'home_1',
        type: ExploreListingType.home,
        title: 'Sunlit 3 Bed Family Flat',
        description: 'Spacious flat near park with lift & generator.',
        price: 28000,
        priceUnit: 'PER_MONTH',
        subTypeLabel: 'Family Flat',
        featuredImageUrl: '',
        address: 'House 12, Road 4',
        area: 'Banani',
        city: 'Dhaka',
        amenities: ['Lift', 'Generator', 'Parking'],
        contactPhone: '+8801712345678',
        isFeatured: true,
        isVerified: true,
        bedrooms: 3,
        bathrooms: 2,
        sizeSqFt: 1450,
      ),
      const ExploreListingItem(
        id: 'turf_1',
        type: ExploreListingType.turf,
        title: 'Rooftop FIFA 5v5 Arena',
        description: 'FIFA grade artificial turf with floodlights.',
        price: 2500,
        priceUnit: 'PER_HOUR',
        subTypeLabel: 'Football',
        featuredImageUrl: '',
        address: 'Satmasjid Road',
        area: 'Dhanmondi',
        city: 'Dhaka',
        amenities: ['Floodlights', 'Changing Room'],
        isFeatured: false,
        slotDurationMinutes: 60,
        hasFloodlights: true,
      ),
    ];

    final fakeRepo = _FakeListingRepository(seededItems: seeded);
    await tester.pumpWidget(_wrapWithApp(const ExploreTab(), fakeRepo));
    await tester.pumpAndSettle();

    expect(find.text('Find your next space'), findsOneWidget);
    expect(find.text('Browse by Category'), findsOneWidget);
    // All 4 category image cards visible immediately in the 2x2 grid
    expect(find.text('Flats & Seats'), findsOneWidget);
    expect(find.text('Hotels & Resorts'), findsOneWidget);
    expect(find.text('Hourly Pitches'), findsOneWidget);
    expect(find.text('Verified Deeds'), findsOneWidget);
    expect(find.byType(FeaturedSpotCard), findsOneWidget);

    final mainScrollable = find.byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('latest_spaces_carousel')),
      260,
      scrollable: mainScrollable,
    );
    // Slide Latest Spaces listing carousel left-right horizontally
    final latestScrollable = find
        .descendant(
          of: find.byKey(const ValueKey('latest_spaces_carousel')),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Rooftop FIFA 5v5 Arena'),
      200,
      scrollable: latestScrollable,
    );
    expect(find.text('Rooftop FIFA 5v5 Arena'), findsOneWidget);

    // Tap search filter icon -> opens 4-type selection (NOT High/Low sort)
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('search_type_filter_button')),
      -260,
      scrollable: mainScrollable,
    );
    await tester.tap(find.byKey(const ValueKey('search_type_filter_button')));
    await tester.pumpAndSettle();
    expect(find.text('Select Listing Type'), findsOneWidget);
    expect(find.text('Price: Low to High'), findsNothing);
    await tester.tap(find.text('Sports Turfs').last);
    await tester.pumpAndSettle();

    // Tap Browse by Category 'Sports Turfs' card -> opens dedicated CategoryListingsScreen with full filters
    final turfCategoryCard = find.ancestor(
      of: find.text('Hourly Pitches'),
      matching: find.byType(CategoryShowcaseCard),
    );
    await tester.tap(turfCategoryCard);
    await tester.pumpAndSettle();
    expect(find.byType(CategoryListingsScreen), findsOneWidget);
    expect(find.text('Rent Flats'), findsNothing);
    expect(find.text('Hotel Stays'), findsNothing);
    expect(find.text('Buy Property'), findsNothing);
    expect(find.text('Football'), findsWidgets);
    expect(find.text('Cricket'), findsOneWidget);
    expect(find.text('Rooftop FIFA 5v5 Arena'), findsOneWidget);

    // Open full filter modal -> verify Budget Range RangeSlider replaces fixed caps
    await tester.tap(find.byKey(const ValueKey('category_full_filters_button')));
    await tester.pumpAndSettle();
    expect(find.text('Budget Range'), findsOneWidget);
    expect(find.byKey(const ValueKey('budget_range_slider')), findsOneWidget);
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();

    // Tap listing card inside CategoryListingsScreen -> opens Quick-View sheet
    await tester.tap(find.byType(ExploreListingCard).first);
    await tester.pumpAndSettle();
    expect(find.text('About this space'), findsOneWidget);
    expect(find.text('FIFA grade artificial turf with floodlights.'),
        findsOneWidget);
    Navigator.of(tester.element(find.text('About this space'))).pop();
    await tester.pumpAndSettle();

    // Pop CategoryListingsScreen back to Home ExploreTab
    Navigator.of(tester.element(find.byType(CategoryListingsScreen))).pop();
    await tester.pumpAndSettle();

    // Sign in and tap bottom 'List Now' -> opens picker with all 4 listing forms
    await AuthService.instance.signIn(
      name: 'Host User',
      email: 'host@findbookstay.com',
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('List Now'),
      260,
      scrollable: mainScrollable,
    );
    await tester.ensureVisible(find.text('List Now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('List Now'));
    await tester.pumpAndSettle();
    expect(find.text('What would you like to list?'), findsOneWidget);
    await tester.tap(find.text('Verified Deeds').last);
    await tester.pumpAndSettle();
    expect(find.byType(CreatePropertyScreen), findsOneWidget);
  });

  testWidgets('Polished location selector picks city/area on Home and Create form',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeRepo = _FakeListingRepository(seededItems: const []);
    await tester.pumpWidget(_wrapWithApp(const ExploreTab(), fakeRepo));
    await tester.pumpAndSettle();

    // Tap polished location selector pill on Home
    await tester.tap(find.byKey(const ValueKey('home_location_pill')));
    await tester.pumpAndSettle();
    expect(find.text('Choose Location'), findsOneWidget);

    // Pick 'Gulshan' under Dhaka -> closes sheet and updates Home pill
    await tester.tap(find.text('Gulshan').last);
    await tester.pumpAndSettle();
    expect(find.text('Gulshan, Dhaka'), findsOneWidget);

    // Check Quick Pick City & Area + Address Preview in CreateHomeScreen
    await tester.pumpWidget(_wrapWithApp(const CreateHomeScreen(), fakeRepo));
    await tester.pumpAndSettle();

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Quick Pick City & Area'),
      260,
      scrollable: mainScrollable,
    );
    expect(find.text('Quick Pick City & Area'), findsOneWidget);

    // Tap quick neighborhood chip 'Banani' inside Location section
    await tester.ensureVisible(find.text('Banani').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banani').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Address Preview:'), findsOneWidget);
  });
}
