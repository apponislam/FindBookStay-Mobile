import 'package:flutter_riverpod/flutter_riverpod.dart';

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
