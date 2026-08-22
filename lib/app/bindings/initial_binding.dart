import 'package:get/get.dart';

import '../../core/services/audio_service.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/repositories/adhkar_repository_impl.dart';
import '../../data/repositories/favorites_repository_impl.dart';
import '../../data/sources/local_adhkar_source.dart';
import '../../domain/repositories/adhkar_repository.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../domain/usecases/get_all_categories.dart';
import '../../domain/usecases/get_category_adhkar.dart';
import '../../domain/usecases/get_dhikr_progress.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/search_adhkar.dart';
import '../../domain/usecases/toggle_favorite.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<StorageService>()) {
      Get.put<StorageService>(StorageService().init(), permanent: true);
    }
    if (!Get.isRegistered<AudioService>()) {
      Get.put<AudioService>(AudioService(), permanent: true);
    }
    if (!Get.isRegistered<NotificationService>()) {
      Get.put<NotificationService>(NotificationService(), permanent: true);
    }
    if (!Get.isRegistered<HapticService>()) {
      Get.put<HapticService>(HapticService(), permanent: true);
    }

    Get.lazyPut<LocalAdhkarSource>(() => LocalAdhkarSource(), fenix: true);
    Get.lazyPut<AdhkarRepository>(
      () => AdhkarRepositoryImpl(Get.find()),
      fenix: true,
    );
    Get.lazyPut<FavoritesRepository>(
      () => FavoritesRepositoryImpl(Get.find(), Get.find()),
      fenix: true,
    );

    Get.lazyPut(() => GetAllCategories(Get.find()), fenix: true);
    Get.lazyPut(() => GetCategoryAdhkar(Get.find()), fenix: true);
    Get.lazyPut(() => SearchAdhkar(Get.find()), fenix: true);
    Get.lazyPut(() => ToggleFavorite(Get.find()), fenix: true);
    Get.lazyPut(() => GetFavorites(Get.find()), fenix: true);
    Get.lazyPut(() => GetDhikrProgress(Get.find()), fenix: true);
  }
}
