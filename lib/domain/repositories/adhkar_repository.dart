import '../entities/category_entity.dart';
import '../entities/dhikr_entity.dart';
import '../entities/search_result_entity.dart';

abstract class AdhkarRepository {
  Future<List<CategoryEntity>> getAllCategories();

  Future<CategoryEntity?> getCategory(int categoryId);

  Future<List<DhikrEntity>> getCategoryAdhkar(int categoryId);

  Future<SearchResultEntity> search(String query);
}
