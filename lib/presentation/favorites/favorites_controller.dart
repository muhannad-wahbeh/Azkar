import 'package:get/get.dart';

import '../../core/extensions/string_extensions.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/audio_path_resolver.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/toggle_favorite.dart';

class FavoritesController extends GetxController {
  FavoritesController(
    this._getFavorites,
    this._toggleFavorite,
    this._audio,
    this._storage,
  );

  final GetFavorites _getFavorites;
  final ToggleFavorite _toggleFavorite;
  final AudioService _audio;
  final StorageService _storage;

  final RxList<DhikrEntity> favorites = <DhikrEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  @override
  void onReady() {
    super.onReady();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    error.value = '';
    try {
      favorites.assignAll(await _getFavorites());
    } catch (exception) {
      error.value = 'تعذر تحميل المفضلات. حاول مجدداً.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> remove(DhikrEntity dhikr) async {
    await _toggleFavorite(dhikr.categoryId, dhikr.id);
    favorites.removeWhere((item) => item.storageKey == dhikr.storageKey);
  }

  Future<void> play(DhikrEntity dhikr) async {
    if (!_storage.audioEnabled) {
      return;
    }
    await _audio.playAsset(
      AudioPathResolver.resolve(dhikr.audio),
      title: dhikr.text.preview(40),
    );
  }
}
