import '../entities/dhikr_entity.dart';
import '../repositories/favorites_repository.dart';

class GetFavorites {
  const GetFavorites(this._repository);

  final FavoritesRepository _repository;

  Future<List<DhikrEntity>> call() => _repository.getFavorites();
}
