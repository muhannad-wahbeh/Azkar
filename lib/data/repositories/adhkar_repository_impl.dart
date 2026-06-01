import '../../core/extensions/string_extensions.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/adhkar_repository.dart';
import '../sources/local_adhkar_source.dart';

class AdhkarRepositoryImpl implements AdhkarRepository {
  AdhkarRepositoryImpl(this._source);

  final LocalAdhkarSource _source;

  @override
  Future<List<CategoryEntity>> getAllCategories() => _source.loadCategories();

  @override
  Future<CategoryEntity?> getCategory(int categoryId) async {
    final categories = await _source.loadCategories();
    return categories.cast<CategoryEntity?>().firstWhere(
      (category) => category?.id == categoryId,
      orElse: () => null,
    );
  }

  @override
  Future<List<DhikrEntity>> getCategoryAdhkar(int categoryId) async {
    final category = await getCategory(categoryId);
    return category?.adhkar ?? const [];
  }

  @override
  Future<SearchResultEntity> search(String query) async {
    final normalizedQuery = query.normalizedArabic;
    if (normalizedQuery.isEmpty) {
      return const SearchResultEntity(categories: [], adhkar: []);
    }

    final categories = await _source.loadCategories();
    final categoryResults = categories
        .where(
          (category) =>
              category.category.normalizedArabic.contains(normalizedQuery),
        )
        .toList(growable: false);
    final dhikrResults = categories
        .expand((category) => category.adhkar)
        .where((dhikr) => dhikr.text.normalizedArabic.contains(normalizedQuery))
        .toList(growable: false);

    return SearchResultEntity(
      categories: categoryResults,
      adhkar: dhikrResults,
    );
  }
}
