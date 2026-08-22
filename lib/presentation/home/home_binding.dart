import 'package:get/get.dart';

import '../favorites/favorites_controller.dart';
import '../settings/settings_controller.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController(Get.find()));

    // The embedded favorites/settings tabs inside HomeScreen need their
    // controllers available. Register them only if they are not already
    // registered by their standalone bindings.
    if (!Get.isRegistered<FavoritesController>()) {
      Get.lazyPut(
        () => FavoritesController(Get.find(), Get.find(), Get.find(), Get.find()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<SettingsController>()) {
      Get.lazyPut(
        () => SettingsController(Get.find(), Get.find(), Get.find()),
        fenix: true,
      );
    }
  }
}
