import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../core/extensions/string_extensions.dart';
import '../widgets/empty_state_widget.dart';
import 'favorites_controller.dart';

class FavoritesScreen extends GetView<FavoritesController> {
  const FavoritesScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final content = Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.error.value.isNotEmpty) {
        return EmptyStateWidget(
          icon: Icons.error_outline_rounded,
          title: controller.error.value,
        );
      }
      if (controller.favorites.isEmpty) {
        return const EmptyStateWidget(
          icon: Icons.favorite_border_rounded,
          title: 'لا يوجد مفضلات بعد',
          subtitle: 'أضف الأذكار القريبة منك لتظهر هنا',
        );
      }

      return RefreshIndicator(
        onRefresh: controller.loadFavorites,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.favorites.length,
          itemBuilder: (context, index) {
            final dhikr = controller.favorites[index];
            return Dismissible(
              key: ValueKey(dhikr.storageKey),
              direction: DismissDirection.startToEnd,
              confirmDismiss: (_) async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('إزالة من المفضلة'),
                    content: const Text(
                      'هل تريد إزالة هذا الذكر من المفضلة؟',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('إلغاء'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('إزالة'),
                      ),
                    ],
                  ),
                );
                return result ?? false;
              },
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                color: Colors.redAccent,
                child: const Icon(Icons.delete_rounded, color: Colors.white),
              ),
              onDismissed: (_) => controller.remove(dhikr),
              child: Card(
                elevation: 0,
                child: ListTile(
                  onTap: () => Get.toNamed(
                    Routes.dhikrDetail,
                    arguments: {
                      'categoryId': dhikr.categoryId,
                      'dhikrId': dhikr.id,
                    },
                  ),
                  leading: IconButton(
                    tooltip: 'تشغيل',
                    onPressed: () => controller.play(dhikr),
                    icon: const Icon(Icons.play_arrow_rounded),
                  ),
                  title: Text(
                    dhikr.text.preview(96),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 19,
                      height: 1.7,
                    ),
                  ),
                  subtitle: Text(
                    dhikr.categoryName,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: 'إزالة',
                    onPressed: () => controller.remove(dhikr),
                    icon: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });

    if (embedded) {
      return SafeArea(child: content);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'المفضلة',
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800),
        ),
      ),
      body: content,
    );
  }
}
