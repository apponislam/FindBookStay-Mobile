import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/explore_listing_item.dart';

/// Remote datasource for creating Home, Stay, Turf, and Property listings.
/// Uses `uploadListingImages`-compatible multipart payloads when image files are attached,
/// serializing structured fields under `data` JSON so numeric/boolean/nested types are preserved.
abstract class ListingRemoteDataSource {
  Future<Map<String, dynamic>> createHome(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  });

  Future<Map<String, dynamic>> createStay(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  });

  Future<Map<String, dynamic>> createTurf(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  });

  Future<Map<String, dynamic>> createProperty(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  });

  Future<List<ExploreListingItem>> fetchExploreListings({
    int categoryIndex = 0,
    String? searchTerm,
    String? city,
    bool featuredOnly = false,
  });
}

class ListingRemoteDataSourceImpl implements ListingRemoteDataSource {
  final DioClient dioClient;

  ListingRemoteDataSourceImpl({required this.dioClient});

  Future<Map<String, dynamic>> _submitListing(
    String endpoint,
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) async {
    final hasFeatured =
        featuredImagePath != null && featuredImagePath.trim().isNotEmpty;
    final validGallery =
        galleryImagePaths.where((p) => p.trim().isNotEmpty).take(15).toList();

    dynamic requestBody;
    if (!hasFeatured && validGallery.isEmpty) {
      requestBody = payload;
    } else {
      final formMap = <String, dynamic>{
        'data': jsonEncode(payload),
      };

      if (hasFeatured) {
        final fileName = featuredImagePath.split(RegExp(r'[\\/]')).last;
        formMap['featuredImage'] = await MultipartFile.fromFile(
          featuredImagePath,
          filename: fileName,
        );
      }

      if (validGallery.isNotEmpty) {
        final galleryFiles = <MultipartFile>[];
        for (final path in validGallery) {
          final fileName = path.split(RegExp(r'[\\/]')).last;
          galleryFiles.add(
            await MultipartFile.fromFile(path, filename: fileName),
          );
        }
        formMap['images'] = galleryFiles;
      }

      requestBody = FormData.fromMap(formMap);
    }

    final response = await dioClient.post(
      endpoint,
      data: requestBody,
    );

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
    }
    return const {};
  }

  @override
  Future<Map<String, dynamic>> createHome(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) {
    return _submitListing(
      ApiEndpoints.homes,
      payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    );
  }

  @override
  Future<Map<String, dynamic>> createStay(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) {
    return _submitListing(
      ApiEndpoints.stays,
      payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    );
  }

  @override
  Future<Map<String, dynamic>> createTurf(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) {
    return _submitListing(
      ApiEndpoints.turfs,
      payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    );
  }

  @override
  Future<Map<String, dynamic>> createProperty(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) {
    return _submitListing(
      ApiEndpoints.properties,
      payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    );
  }

  List<ExploreListingItem> _extractItems(
    dynamic raw,
    ExploreListingType type,
  ) {
    List<dynamic> list = const [];
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is List) {
        list = data;
      } else if (data is Map<String, dynamic> && data['data'] is List) {
        list = data['data'] as List;
      } else if (data is Map<String, dynamic> && data['items'] is List) {
        list = data['items'] as List;
      }
    } else if (raw is List) {
      list = raw;
    }

    return list
        .whereType<Map<String, dynamic>>()
        .map((json) => ExploreListingItem.fromJson(json, type))
        .toList();
  }

  Future<List<ExploreListingItem>> _fetchSingleEndpoint(
    String path,
    ExploreListingType type,
    Map<String, dynamic> query,
  ) async {
    final response = await dioClient.get(
      path,
      queryParameters: query.isEmpty ? null : query,
    );
    return _extractItems(response.data, type);
  }

  @override
  Future<List<ExploreListingItem>> fetchExploreListings({
    int categoryIndex = 0,
    String? searchTerm,
    String? city,
    bool featuredOnly = false,
  }) async {
    final query = <String, dynamic>{
      if (searchTerm != null && searchTerm.trim().isNotEmpty)
        'searchTerm': searchTerm.trim(),
      if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      'limit': featuredOnly ? 6 : 12,
    };

    final targets = <(String, ExploreListingType)>[
      if (categoryIndex == 0 || categoryIndex == 1)
        (
          featuredOnly ? ApiEndpoints.featuredHomes : ApiEndpoints.homes,
          ExploreListingType.home,
        ),
      if (categoryIndex == 0 || categoryIndex == 2)
        (
          featuredOnly ? ApiEndpoints.featuredStays : ApiEndpoints.stays,
          ExploreListingType.stay,
        ),
      if (categoryIndex == 0 || categoryIndex == 3)
        (
          featuredOnly ? ApiEndpoints.featuredTurfs : ApiEndpoints.turfs,
          ExploreListingType.turf,
        ),
      if (categoryIndex == 0 || categoryIndex == 4)
        (
          featuredOnly
              ? ApiEndpoints.featuredProperties
              : ApiEndpoints.properties,
          ExploreListingType.property,
        ),
    ];

    final results = await Future.wait(
      targets.map((target) async {
        try {
          return await _fetchSingleEndpoint(target.$1, target.$2, query);
        } catch (_) {
          return <ExploreListingItem>[];
        }
      }),
    );

    final merged = results.expand((list) => list).toList();
    merged.sort((a, b) {
      final typeCmp = a.type.index.compareTo(b.type.index);
      if (typeCmp != 0) return typeCmp;
      final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return merged;
  }
}
