import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';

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
}
