import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/audio_service.dart';
import '../../core/extensions/string_extensions.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/audio_path_resolver.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/usecases/get_category_adhkar.dart';
import '../../domain/usecases/toggle_favorite.dart';

class AdhkarListController extends GetxController {
  AdhkarListController(
    this._getCategoryAdhkar,
    this._toggleFavorite,
    this._storage,
    this._audio,
    this._haptic,
  );

  final GetCategoryAdhkar _getCategoryAdhkar;
  final ToggleFavorite _toggleFavorite;
  final StorageService _storage;
  final AudioService _audio;
  final HapticService _haptic;

  final Rxn<CategoryEntity> category = Rxn<CategoryEntity>();
  final RxList<DhikrEntity> adhkar = <DhikrEntity>[].obs;
  final RxMap<int, int> counters = <int, int>{}.obs;
  final RxSet<String> favorites = <String>{}.obs;
  final RxBool isLoading = true.obs;
  final RxString error = ''.obs;

  int get categoryId => category.value?.id ?? _readCategoryId();

  AudioService get audio => _audio;

  @override
  void onReady() {
    super.onReady();
    loadCategory();
  }

  Future<void> loadCategory() async {
    isLoading.value = true;
    error.value = '';
    try {
      final id = _readCategoryId();
      final loadedCategory = await _getCategoryAdhkar.getCategory(id);
      category.value = loadedCategory;
      adhkar.assignAll(loadedCategory?.adhkar ?? const []);
      counters.assignAll({
        for (final item in adhkar) item.id: _storage.getProgress(id, item.id),
      });
      favorites.assignAll(_storage.getAllFavoriteKeys());
    } catch (exception) {
      error.value = 'تعذر تحميل الأذكار. حاول مجدداً.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> incrementCounter(DhikrEntity dhikr) async {
    final current = counters[dhikr.id] ?? 0;
    final next = current >= dhikr.count ? dhikr.count : current + 1;
    counters[dhikr.id] = next;
    await _storage.saveProgress(dhikr.categoryId, dhikr.id, next);
    if (next >= dhikr.count) {
      await _haptic.success();
    } else {
      await _haptic.lightImpact();
    }
  }

  Future<void> resetCounter(DhikrEntity dhikr) async {
    counters[dhikr.id] = 0;
    await _storage.resetProgress(dhikr.categoryId, dhikr.id);
  }

  Future<void> resetAllCounters() async {
    await _storage.resetAllProgress(categoryId);
    counters.assignAll({for (final item in adhkar) item.id: 0});
  }

  Future<void> markAllComplete() async {
    for (final item in adhkar) {
      counters[item.id] = item.count;
      await _storage.saveProgress(item.categoryId, item.id, item.count);
    }
  }

  bool isFavorite(DhikrEntity dhikr) => favorites.contains(dhikr.storageKey);

  Future<void> toggleFavorite(DhikrEntity dhikr) async {
    final isNowFavorite = await _toggleFavorite(dhikr.categoryId, dhikr.id);
    if (isNowFavorite) {
      favorites.add(dhikr.storageKey);
    } else {
      favorites.remove(dhikr.storageKey);
    }
  }

  Future<void> playDhikrAudio(DhikrEntity dhikr) async {
    if (!_storage.audioEnabled) {
      return;
    }
    await _audio.playAsset(
      AudioPathResolver.resolve(dhikr.audio),
      title: dhikr.text.preview(40),
    );
  }

  Future<void> playCategoryAudio() async {
    final current = category.value;
    if (current == null || !_storage.audioEnabled) {
      return;
    }
    await _audio.playAsset(
      AudioPathResolver.resolve(current.audio),
      title: current.category,
    );
  }

  Future<void> shareDhikr(DhikrEntity dhikr) {
    return SharePlus.instance.share(
      ShareParams(text: '${dhikr.text}\n\n${dhikr.categoryName}'),
    );
  }

  int _readCategoryId() {
    final arguments = Get.arguments;
    if (arguments is int) {
      return arguments;
    }
    if (arguments is CategoryEntity) {
      return arguments.id;
    }
    if (arguments is Map && arguments['categoryId'] is int) {
      return arguments['categoryId'] as int;
    }
    return 1;
  }
}
