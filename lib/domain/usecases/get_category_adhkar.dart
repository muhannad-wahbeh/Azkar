import '../entities/category_entity.dart';
import '../entities/dhikr_entity.dart';
import '../repositories/adhkar_repository.dart';

class GetCategoryAdhkar {
  const GetCategoryAdhkar(this._repository);

  final AdhkarRepository _repository;

  Future<CategoryEntity?> getCategory(int categoryId) {
    return _repository.getCategory(categoryId);
  }

  Future<List<DhikrEntity>> call(int categoryId) {
    return _repository.getCategoryAdhkar(categoryId);
  }
}
