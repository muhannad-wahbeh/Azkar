import '../entities/search_result_entity.dart';
import '../repositories/adhkar_repository.dart';

class SearchAdhkar {
  const SearchAdhkar(this._repository);

  final AdhkarRepository _repository;

  Future<SearchResultEntity> call(String query) => _repository.search(query);
}
