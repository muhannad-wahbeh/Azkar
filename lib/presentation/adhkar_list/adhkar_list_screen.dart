import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../widgets/empty_state_widget.dart';
import 'adhkar_list_controller.dart';
import 'widgets/audio_player_bar.dart';
import 'widgets/dhikr_card.dart';

class AdhkarListScreen extends GetView<AdhkarListController> {
  const AdhkarListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: Text(
            controller.category.value?.category ?? 'الأذكار',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'استمع للكل',
              onPressed: controller.playCategoryAudio,
              icon: const Icon(Icons.graphic_eq_rounded),
            ),
            PopupMenuButton<String>(
              tooltip: 'خيارات',
              onSelected: (value) {
                if (value == 'complete') {
                  controller.markAllComplete();
                } else if (value == 'reset') {
                  controller.resetAllCounters();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'complete',
                  child: Text('تحديد الكل كمكتمل'),
                ),
                PopupMenuItem(value: 'reset', child: Text('إعادة كل العدادات')),
              ],
            ),
          ],
        ),
        body: controller.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : controller.error.value.isNotEmpty
            ? EmptyStateWidget(
                icon: Icons.error_outline_rounded,
                title: controller.error.value,
              )
            : controller.adhkar.isEmpty
            ? const EmptyStateWidget(
                icon: Icons.menu_book_rounded,
                title: 'لا توجد أذكار',
              )
            : Stack(
                children: [
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 112, top: 8),
                    itemCount: controller.adhkar.length,
                    itemBuilder: (context, index) {
                      final dhikr = controller.adhkar[index];
                      return Obx(
                        () => DhikrCard(
                          dhikr: dhikr,
                          currentCount: controller.counters[dhikr.id] ?? 0,
                          isFavorite: controller.isFavorite(dhikr),
                          onIncrement: () => controller.incrementCounter(dhikr),
                          onReset: () => controller.resetCounter(dhikr),
                          onPlay: () => controller.playDhikrAudio(dhikr),
                          onFavorite: () => controller.toggleFavorite(dhikr),
                          onShare: () => controller.shareDhikr(dhikr),
                        ),
                      );
                    },
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: AudioPlayerBar(audio: controller.audio),
                  ),
                ],
              ),
      ),
    );
  }
}
