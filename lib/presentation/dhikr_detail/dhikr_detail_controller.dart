import 'package:get/get.dart';

import '../../core/extensions/string_extensions.dart';
import '../../core/services/audio_service.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/audio_path_resolver.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/usecases/get_category_adhkar.dart';

class DhikrDetailController extends GetxController {
  DhikrDetailController(
    this._getCategoryAdhkar,
    this._storage,
    this._audio,
    this._haptic,
  );

  final GetCategoryAdhkar _getCategoryAdhkar;
  final StorageService _storage;
  final AudioService _audio;
  final HapticService _haptic;

  final Rxn<CategoryEntity> category = Rxn<CategoryEntity>();
  final RxList<DhikrEntity> adhkar = <DhikrEntity>[].obs;
  final RxInt currentIndex = 0.obs;
  final RxMap<int, int> counters = <int, int>{}.obs;
  final RxDouble fontScale = 1.15.obs;
  final RxString error = ''.obs;

  DhikrEntity? get currentDhikr {
    if (adhkar.isEmpty || currentIndex.value >= adhkar.length) {
      return null;
    }
    return adhkar[currentIndex.value];
  }

  @override
  void onReady() {
    super.onReady();
    fontScale.value = _storage.fontScale + 0.15;
    load();
  }

  Future<void> load() async {
    error.value = '';
    try {
      final args = Get.arguments;
      final categoryId = args is Map ? args['categoryId'] as int? ?? 1 : 1;
      final dhikrId = args is Map ? args['dhikrId'] as int? : null;
      final loadedCategory = await _getCategoryAdhkar.getCategory(categoryId);
      category.value = loadedCategory;
      adhkar.assignAll(loadedCategory?.adhkar ?? const []);
      counters.assignAll({
        for (final item in adhkar)
          item.id: _storage.getProgress(item.categoryId, item.id),
      });
      if (dhikrId != null) {
        final index = adhkar.indexWhere((item) => item.id == dhikrId);
        if (index >= 0) {
          currentIndex.value = index;
        }
      }
    } catch (exception) {
      error.value = 'تعذر تحميل الذكر. حاول مجدداً.';
    }
  }

  Future<void> increment() async {
    final dhikr = currentDhikr;
    if (dhikr == null) {
      return;
    }
    final current = counters[dhikr.id] ?? 0;
    final wasComplete = current >= dhikr.count;
    final updatedCount = current >= dhikr.count ? dhikr.count : current + 1;
    counters[dhikr.id] = updatedCount;
    await _storage.saveProgress(dhikr.categoryId, dhikr.id, updatedCount);
    if (updatedCount >= dhikr.count) {
      await _haptic.success();
      if (!wasComplete &&
          _storage.autoAdvanceDhikr &&
          currentIndex.value < adhkar.length - 1) {
        next();
      }
    } else {
      await _haptic.lightImpact();
    }
  }

  Future<void> reset() async {
    final dhikr = currentDhikr;
    if (dhikr == null) {
      return;
    }
    counters[dhikr.id] = 0;
    await _storage.resetProgress(dhikr.categoryId, dhikr.id);
  }

  void next() {
    if (currentIndex.value < adhkar.length - 1) {
      currentIndex.value++;
    }
  }

  void previous() {
    if (currentIndex.value > 0) {
      currentIndex.value--;
    }
  }

  void increaseFont() {
    fontScale.value = (fontScale.value + 0.1).clamp(0.9, 1.8);
    _storage.fontScale = fontScale.value - 0.15;
  }

  void decreaseFont() {
    fontScale.value = (fontScale.value - 0.1).clamp(0.9, 1.8);
    _storage.fontScale = fontScale.value - 0.15;
  }

  Future<void> playAudio() async {
    final dhikr = currentDhikr;
    if (dhikr == null || !_storage.audioEnabled) {
      return;
    }
    await _audio.playAsset(
      AudioPathResolver.resolve(dhikr.audio),
      title: dhikr.text.preview(40),
    );
  }
}
