import '../../domain/explore_listing_item.dart';
import '../datasources/listing_remote_datasource.dart';

abstract class ListingRepository {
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

class ListingRepositoryImpl implements ListingRepository {
  final ListingRemoteDataSource remoteDataSource;

  ListingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Map<String, dynamic>> createHome(
    Map<String, dynamic> payload, {
    String? featuredImagePath,
    List<String> galleryImagePaths = const [],
  }) {
    return remoteDataSource.createHome(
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
    return remoteDataSource.createStay(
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
    return remoteDataSource.createTurf(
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
    return remoteDataSource.createProperty(
      payload,
      featuredImagePath: featuredImagePath,
      galleryImagePaths: galleryImagePaths,
    );
  }

  @override
  Future<List<ExploreListingItem>> fetchExploreListings({
    int categoryIndex = 0,
    String? searchTerm,
    String? city,
    bool featuredOnly = false,
  }) {
    return remoteDataSource.fetchExploreListings(
      categoryIndex: categoryIndex,
      searchTerm: searchTerm,
      city: city,
      featuredOnly: featuredOnly,
    );
  }
}
