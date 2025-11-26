class FavoritesState {
  final Set<String> favoriteIds;
  final bool isLoading;

  const FavoritesState({
    required this.favoriteIds,
    this.isLoading = false,
  });

  factory FavoritesState.initial() => const FavoritesState(favoriteIds: {});

  FavoritesState copyWith({
    Set<String>? favoriteIds,
    bool? isLoading,
  }) {
    return FavoritesState(
      favoriteIds: favoriteIds ?? this.favoriteIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool isFavorite(String productId) => favoriteIds.contains(productId);
}