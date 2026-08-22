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

      if (controller.error.value.isNotEmpty) {
        return _ErrorView(
          message: controller.error.value,
          onRetry: controller.loadCategories,
        );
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
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 20,
                bottom: 16,
              ),
              title: const Text(
                'أذكاري',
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
                      'أذكار وأدعية من تطبيق أذكاري',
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
                childAspectRatio: 1.5,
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

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 56,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
