import 'package:get/get.dart';

import 'favorites_controller.dart';

class FavoritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => FavoritesController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
  }
}
