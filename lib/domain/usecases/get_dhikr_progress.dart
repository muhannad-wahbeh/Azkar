import '../../core/services/storage_service.dart';

class GetDhikrProgress {
  const GetDhikrProgress(this._storage);

  final StorageService _storage;

  int call(int categoryId, int dhikrId) {
    return _storage.getProgress(categoryId, dhikrId);
  }
}
