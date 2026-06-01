import '../entities/dhikr_entity.dart';

abstract class FavoritesRepository {
  bool isFavorite(int categoryId, int dhikrId);

  Future<bool> toggleFavorite(int categoryId, int dhikrId);

  List<String> getFavoriteKeys();

  Future<List<DhikrEntity>> getFavorites();
}
