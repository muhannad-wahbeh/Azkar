import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/extensions/string_extensions.dart';
import '../widgets/arabic_text.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/geometric_pattern_widget.dart';
import '../widgets/tasbih_counter.dart';
import 'dhikr_detail_controller.dart';

class DhikrDetailScreen extends GetView<DhikrDetailController> {
  const DhikrDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.category.value?.category ?? 'قراءة الذكر',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'تصغير الخط',
            onPressed: controller.decreaseFont,
            icon: const Icon(Icons.text_decrease_rounded),
          ),
          IconButton(
            tooltip: 'تكبير الخط',
            onPressed: controller.increaseFont,
            icon: const Icon(Icons.text_increase_rounded),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.error.value.isNotEmpty) {
          return EmptyStateWidget(
            icon: Icons.error_outline_rounded,
            title: controller.error.value,
          );
        }
        final dhikr = controller.currentDhikr;
        if (dhikr == null) {
          return const EmptyStateWidget(
            icon: Icons.menu_book_rounded,
            title: 'لا يوجد ذكر',
          );
        }
        final current = controller.counters[dhikr.id] ?? 0;

        return Stack(
          children: [
            GeometricPatternWidget(
              opacity: Theme.of(context).brightness == Brightness.dark
                  ? 0.05
                  : 0.08,
              cellSize: 76,
            ),
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
                    child: Column(
                      children: [
                        ArabicText(
                          dhikr.text,
                          textAlign: TextAlign.center,
                          scale: controller.fontScale.value,
                          display: true,
                        ),
                        const SizedBox(height: 28),
                        TasbihCounter(
                          current: current,
                          total: dhikr.count,
                          onTap: controller.increment,
                          onReset: controller.reset,
                          size: 128,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${(controller.currentIndex.value + 1).toArabicString()} / ${controller.adhkar.length.toArabicString()}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'التالي',
                          onPressed: controller.currentIndex.value <
                                  controller.adhkar.length - 1
                              ? controller.next
                              : null,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: controller.playAudio,
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('استماع'),
                        ),
                        const Spacer(),
                        IconButton.filledTonal(
                          tooltip: 'السابق',
                          onPressed: controller.currentIndex.value > 0
                              ? controller.previous
                              : null,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
