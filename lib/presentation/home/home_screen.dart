import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../favorites/favorites_screen.dart';
import '../settings/settings_screen.dart';
import '../widgets/geometric_pattern_widget.dart';
import '../widgets/loading_shimmer.dart';
import 'home_controller.dart';
import 'widgets/category_card.dart';
import 'widgets/featured_banner.dart';
import 'widgets/search_bar_widget.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentTab.value,
          children: const [
            _HomeTab(),
            FavoritesScreen(embedded: true),
            SettingsScreen(embedded: true),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.currentTab.value,
          onDestinationSelected: (index) => controller.currentTab.value = index,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_rounded),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'الإعدادات',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTab extends GetView<HomeController> {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const LoadingShimmer(itemCount: 10);
      }

      return CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 268,
            pinned: true,
            actions: [
              IconButton(
                tooltip: 'بحث',
                onPressed: controller.openSearch,
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                tooltip: 'الإعدادات',
                onPressed: controller.openSettings,
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 20,
                bottom: 16,
              ),
              title: const Text(
                'حصن المسلم',
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontWeight: FontWeight.w700,
                  color: AppColors.lightGoldLight,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                        colors: [
                          AppColors.lightPrimaryGreen,
                          Color(0xFF0F3A2A),
                        ],
                      ),
                    ),
                  ),
                  const GeometricPatternWidget(
                    color: AppColors.lightGoldLight,
                    opacity: 0.1,
                    cellSize: 70,
                  ),
                  PositionedDirectional(
                    start: 18,
                    end: 18,
                    bottom: 58,
                    child: Text(
                      'أذكار وأدعية من كتاب حصن المسلم',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SearchBarWidget(onTap: controller.openSearch),
          ),
          if (controller.featuredCategory != null)
            SliverToBoxAdapter(
              child: FeaturedBanner(
                category: controller.featuredCategory!,
                onStart: () =>
                    controller.navigateToCategory(controller.featuredCategory!),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              itemCount: controller.categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                final category = controller.categories[index];
                return AnimationConfiguration.staggeredGrid(
                  position: index,
                  columnCount: 2,
                  duration: const Duration(milliseconds: 400),
                  child: SlideAnimation(
                    verticalOffset: 48,
                    curve: Curves.easeOutCubic,
                    child: FadeInAnimation(
                      child: CategoryCard(
                        category: category,
                        onTap: () => controller.navigateToCategory(category),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
