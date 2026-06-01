import 'package:get/get.dart';

import 'dhikr_detail_controller.dart';

class DhikrDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () =>
          DhikrDetailController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
  }
}
