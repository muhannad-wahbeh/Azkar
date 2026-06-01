import 'package:get/get.dart';

import '../../presentation/adhkar_list/adhkar_list_binding.dart';
import '../../presentation/adhkar_list/adhkar_list_screen.dart';
import '../../presentation/dhikr_detail/dhikr_detail_binding.dart';
import '../../presentation/dhikr_detail/dhikr_detail_screen.dart';
import '../../presentation/favorites/favorites_binding.dart';
import '../../presentation/favorites/favorites_screen.dart';
import '../../presentation/home/home_binding.dart';
import '../../presentation/home/home_screen.dart';
import '../../presentation/search/search_binding.dart';
import '../../presentation/search/search_screen.dart';
import '../../presentation/settings/settings_binding.dart';
import '../../presentation/settings/settings_screen.dart';
import '../../presentation/splash/splash_binding.dart';
import '../../presentation/splash/splash_screen.dart';
import 'app_routes.dart';

class AppPages {
  const AppPages._();

  static final routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashScreen(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.adhkarList,
      page: () => const AdhkarListScreen(),
      binding: AdhkarListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.dhikrDetail,
      page: () => const DhikrDetailScreen(),
      binding: DhikrDetailBinding(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: Routes.favorites,
      page: () => const FavoritesScreen(),
      binding: FavoritesBinding(),
    ),
    GetPage(
      name: Routes.search,
      page: () => const SearchScreen(),
      binding: SearchBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsScreen(),
      binding: SettingsBinding(),
    ),
  ];
}
