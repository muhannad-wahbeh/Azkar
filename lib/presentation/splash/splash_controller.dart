import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../domain/usecases/get_all_categories.dart';

class SplashController extends GetxController {
  SplashController(this._getAllCategories);

  final GetAllCategories _getAllCategories;
  final RxString error = ''.obs;

  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final minimumSplash = Future<void>.delayed(
      const Duration(milliseconds: 2500),
    );
    try {
      await Future.wait([_getAllCategories(), minimumSplash]);
      Get.offAllNamed(Routes.home);
    } catch (exception) {
      error.value = exception.toString();
    }
  }
}
