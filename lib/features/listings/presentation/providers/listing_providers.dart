import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/listing_remote_datasource.dart';
import '../../data/repositories/listing_repository.dart';

final listingRemoteDataSourceProvider = Provider<ListingRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return ListingRemoteDataSourceImpl(dioClient: dioClient);
});

final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  final remoteDataSource = ref.watch(listingRemoteDataSourceProvider);
  return ListingRepositoryImpl(remoteDataSource: remoteDataSource);
});
