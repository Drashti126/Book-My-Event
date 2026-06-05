import 'package:flutter_riverpod/flutter_riverpod.dart';

// StateNotifier to store a list of favorite event IDs.
class FavoritesNotifier extends StateNotifier<List<String>> {
  FavoritesNotifier() : super([]);

  void toggleFavorite(String eventId) {
    if (state.contains(eventId)) {
      state = state.where((id) => id != eventId).toList();
    } else {
      state = [...state, eventId];
    }
  }

  bool isFavorite(String eventId) => state.contains(eventId);
}

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, List<String>>((ref) {
  return FavoritesNotifier();
});
