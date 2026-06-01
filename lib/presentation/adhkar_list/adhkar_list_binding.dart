import 'package:get/get.dart';

import 'adhkar_list_controller.dart';

class AdhkarListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => AdhkarListController(
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
        Get.find(),
      ),
    );
  }
}
