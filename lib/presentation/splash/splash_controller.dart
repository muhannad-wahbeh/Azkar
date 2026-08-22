import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../domain/usecases/get_all_categories.dart';

class SplashController extends GetxController {
  SplashController(this._getAllCategories);

  final GetAllCategories _getAllCategories;
  final RxString error = ''.obs;
  final RxBool isRetrying = false.obs;

  @override
  void onReady() {
    super.onReady();
    _bootstrap();
  }

  Future<void> retry() async {
    isRetrying.value = true;
    await _bootstrap();
    isRetrying.value = false;
  }

  Future<void> _bootstrap() async {
    final minimumSplash = Future<void>.delayed(
      const Duration(milliseconds: 2500),
    );
    try {
      error.value = '';
      await Future.wait([_getAllCategories(), minimumSplash]);
      Get.offAllNamed(Routes.home);
    } catch (exception) {
      error.value = 'تعذر تحميل بيانات التطبيق. تحقق من الملفات وحاول مجدداً.';
    }
  }
}
