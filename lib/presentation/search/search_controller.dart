import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/services/storage_service.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/entities/dhikr_entity.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/usecases/search_adhkar.dart';

class AdhkarSearchController extends GetxController {
  AdhkarSearchController(this._searchAdhkar, this._storage);

  final SearchAdhkar _searchAdhkar;
  final StorageService _storage;

  final RxString query = ''.obs;
  final Rx<SearchResultEntity> results = const SearchResultEntity(
    categories: [],
    adhkar: [],
  ).obs;
  final RxList<String> recentSearches = <String>[].obs;
  final RxBool isSearching = false.obs;

  late final Worker _worker;

  @override
  void onInit() {
    super.onInit();
    recentSearches.assignAll(_storage.getRecentSearches());
    _worker = debounce<String>(
      query,
      (_) => runSearch(),
      time: const Duration(milliseconds: 280),
    );
  }

  @override
  void onClose() {
    _worker.dispose();
    super.onClose();
  }

  void updateQuery(String value) {
    query.value = value;
  }

  Future<void> submit(String value) async {
    updateQuery(value);
    await _storage.addRecentSearch(value);
    recentSearches.assignAll(_storage.getRecentSearches());
    // لا نستدعي runSearch مباشرة؛ الـ debounce سيتولى ذلك
  }

  Future<void> runSearch() async {
    final value = query.value.trim();
    if (value.isEmpty) {
      results.value = const SearchResultEntity(categories: [], adhkar: []);
      return;
    }
    isSearching.value = true;
    try {
      results.value = await _searchAdhkar(value);
    } catch (exception) {
      results.value = const SearchResultEntity(categories: [], adhkar: []);
    } finally {
      isSearching.value = false;
    }
  }

  void openCategory(CategoryEntity category) {
    Get.toNamed(Routes.adhkarList, arguments: category.id);
  }

  void openDhikr(DhikrEntity dhikr) {
    Get.toNamed(
      Routes.dhikrDetail,
      arguments: {'categoryId': dhikr.categoryId, 'dhikrId': dhikr.id},
    );
  }
}
