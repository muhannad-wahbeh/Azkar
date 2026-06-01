import 'package:get/get.dart';

import '../favorites/favorites_controller.dart';
import '../settings/settings_controller.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HomeController(Get.find()));
    Get.lazyPut(
      () => FavoritesController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
    Get.lazyPut(
      () => SettingsController(Get.find(), Get.find(), Get.find()),
      fenix: true,
    );
  }
}
