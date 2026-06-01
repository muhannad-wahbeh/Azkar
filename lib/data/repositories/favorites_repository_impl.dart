import '../../domain/entities/dhikr_entity.dart';
import '../../domain/repositories/adhkar_repository.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../core/services/storage_service.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  FavoritesRepositoryImpl(this._storage, this._adhkarRepository);

  final StorageService _storage;
  final AdhkarRepository _adhkarRepository;

  @override
  bool isFavorite(int categoryId, int dhikrId) {
    return _storage.isFavorite(categoryId, dhikrId);
  }

  @override
  Future<bool> toggleFavorite(int categoryId, int dhikrId) async {
    return _storage.toggleFavorite(categoryId, dhikrId);
  }

  @override
  List<String> getFavoriteKeys() => _storage.getAllFavoriteKeys();

  @override
  Future<List<DhikrEntity>> getFavorites() async {
    final keys = getFavoriteKeys().toSet();
    final categories = await _adhkarRepository.getAllCategories();
    return categories
        .expand((category) => category.adhkar)
        .where((dhikr) => keys.contains(dhikr.storageKey))
        .toList(growable: false);
  }
}
