import 'package:get/get.dart';

import '../../core/services/audio_service.dart';
import '../../core/utils/audio_path_resolver.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/toggle_favorite.dart';

class FavoritesController extends GetxController {
  FavoritesController(this._getFavorites, this._toggleFavorite, this._audio);

  final GetFavorites _getFavorites;
  final ToggleFavorite _toggleFavorite;
  final AudioService _audio;

  final RxList<DhikrEntity> favorites = <DhikrEntity>[].obs;
  final RxBool isLoading = true.obs;

  @override
  void onReady() {
    super.onReady();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    isLoading.value = true;
    favorites.assignAll(await _getFavorites());
    isLoading.value = false;
  }

  Future<void> remove(DhikrEntity dhikr) async {
    await _toggleFavorite(dhikr.categoryId, dhikr.id);
    favorites.removeWhere((item) => item.storageKey == dhikr.storageKey);
  }

  Future<void> play(DhikrEntity dhikr) {
    return _audio.playAsset(AudioPathResolver.resolve(dhikr.audio));
  }
}
