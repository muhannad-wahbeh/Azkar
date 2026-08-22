import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/usecases/get_all_categories.dart';

class HomeController extends GetxController {
  HomeController(this._getAllCategories);

  final GetAllCategories _getAllCategories;

  final RxList<CategoryEntity> categories = <CategoryEntity>[].obs;
  final RxBool isLoading = true.obs;
  final RxInt currentTab = 0.obs;
  final RxString error = ''.obs;

  CategoryEntity? get featuredCategory =>
      categories.isEmpty ? null : categories.first;

  @override
  void onReady() {
    super.onReady();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    error.value = '';
    try {
      categories.assignAll(await _getAllCategories());
    } catch (exception) {
      error.value = 'تعذر تحميل الأذكار. تحقق من الملفات وحاول مجدداً.';
    } finally {
      isLoading.value = false;
    }
  }

  void navigateToCategory(CategoryEntity category) {
    Get.toNamed(Routes.adhkarList, arguments: category.id);
  }

  void openSearch() {
    Get.toNamed(Routes.search);
  }

  void openSettings() {
    currentTab.value = 2;
  }
}
