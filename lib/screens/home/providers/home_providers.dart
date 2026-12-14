import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../features/listings/data/repositories/listing_repository.dart';
import '../../../features/listings/domain/explore_listing_item.dart';
import '../../../features/listings/presentation/providers/listing_providers.dart';

/// Sort ordering supported on the Home / Explore feed.
enum ExploreSortOption {
  newest,
  priceLow,
  priceHigh,
}

/// Manages the active category index on [ExploreTab]:
/// - 0: All Spaces
/// - 1: Rent Flats
/// - 2: Hotel Stays
/// - 3: Sports Turfs
/// - 4: Buy Property
class SelectedExploreCategoryNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void selectCategory(int index) {
    state = index;
  }
}

final selectedExploreCategoryProvider =
    NotifierProvider<SelectedExploreCategoryNotifier, int>(
  SelectedExploreCategoryNotifier.new,
);

/// Immutable state backing the redesigned Home / Explore feed.
class ExploreFeedState {
  final List<ExploreListingItem> items;
  final List<ExploreListingItem> featuredItems;
  final bool isLoading;
  final String searchQuery;
  final String? selectedCity;
  final ExploreSortOption sortOption;
  final Set<String> favoriteIds;

  const ExploreFeedState({
    this.items = const [],
    this.featuredItems = const [],
    this.isLoading = false,
    this.searchQuery = '',
    this.selectedCity,
    this.sortOption = ExploreSortOption.newest,
    this.favoriteIds = const {},
  });

  ExploreFeedState copyWith({
    List<ExploreListingItem>? items,
    List<ExploreListingItem>? featuredItems,
    bool? isLoading,
    String? searchQuery,
    String? Function()? selectedCity,
    ExploreSortOption? sortOption,
    Set<String>? favoriteIds,
  }) {
    return ExploreFeedState(
      items: items ?? this.items,
      featuredItems: featuredItems ?? this.featuredItems,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCity: selectedCity != null ? selectedCity() : this.selectedCity,
      sortOption: sortOption ?? this.sortOption,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }
}

/// Orchestrates live discovery queries across Homes, Stays, Turfs, and Properties.
class ExploreFeedNotifier extends Notifier<ExploreFeedState> {
  late ListingRepository _repository;

  @override
  ExploreFeedState build() {
    _repository = ref.watch(listingRepositoryProvider);
    final categoryIndex = ref.watch(selectedExploreCategoryProvider);

    Future.microtask(() => loadFeed(categoryOverride: categoryIndex));
    return const ExploreFeedState(isLoading: true);
  }

  Future<void> loadFeed({int? categoryOverride}) async {
    final int currentCat = ref.read(selectedExploreCategoryProvider);
    final int categoryIndex = categoryOverride ?? currentCat;
    final query = state.searchQuery.trim();
    final city = state.selectedCity;

    state = state.copyWith(isLoading: true);

    try {
      final results = await Future.wait([
        _repository.fetchExploreListings(
          categoryIndex: categoryIndex,
          searchTerm: query.isEmpty ? null : query,
          city: city,
          featuredOnly: false,
        ),
        _repository.fetchExploreListings(
          categoryIndex: categoryIndex,
          searchTerm: query.isEmpty ? null : query,
          city: city,
          featuredOnly: true,
        ),
      ]);

      if (!ref.mounted) return;

      final sortedAll = _applySort(results[0], state.sortOption);
      final featured =
          results[1].isNotEmpty ? results[1] : sortedAll.take(6).toList();

      state = state.copyWith(
        items: sortedAll,
        featuredItems: featured,
        isLoading: false,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> setSearchQuery(String query) async {
    if (state.searchQuery == query) return;
    state = state.copyWith(searchQuery: query);
    await loadFeed();
  }

  Future<void> setCity(String? city) async {
    final normalized =
        (city == null || city.trim().isEmpty) ? null : city.trim();
    if (state.selectedCity == normalized) return;
    state = state.copyWith(selectedCity: () => normalized);
    await loadFeed();
  }

  void setSortOption(ExploreSortOption option) {
    if (state.sortOption == option) return;
    state = state.copyWith(
      sortOption: option,
      items: _applySort(state.items, option),
    );
  }

  Future<void> clearFilters() async {
    ref.read(selectedExploreCategoryProvider.notifier).selectCategory(0);
    state = state.copyWith(
      searchQuery: '',
      selectedCity: () => null,
      sortOption: ExploreSortOption.newest,
    );
    await loadFeed(categoryOverride: 0);
  }

  void toggleFavorite(String id) {
    if (id.isEmpty) return;
    final next = {...state.favoriteIds};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = state.copyWith(favoriteIds: next);
  }

  List<ExploreListingItem> _applySort(
    List<ExploreListingItem> source,
    ExploreSortOption sort,
  ) {
    final list = [...source];
    switch (sort) {
      case ExploreSortOption.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ExploreSortOption.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ExploreSortOption.newest:
        list.sort((a, b) {
          final bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
    }
    return list;
  }
}

final exploreFeedProvider =
    NotifierProvider<ExploreFeedNotifier, ExploreFeedState>(
  ExploreFeedNotifier.new,
);
