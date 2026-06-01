import '../entities/category_entity.dart';
import '../repositories/adhkar_repository.dart';

class GetAllCategories {
  const GetAllCategories(this._repository);

  final AdhkarRepository _repository;

  Future<List<CategoryEntity>> call() => _repository.getAllCategories();
}
