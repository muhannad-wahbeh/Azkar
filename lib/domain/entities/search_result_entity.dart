import 'category_entity.dart';
import 'dhikr_entity.dart';

class SearchResultEntity {
  const SearchResultEntity({required this.categories, required this.adhkar});

  final List<CategoryEntity> categories;
  final List<DhikrEntity> adhkar;

  bool get isEmpty => categories.isEmpty && adhkar.isEmpty;
}
