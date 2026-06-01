import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/dhikr_entity.dart';
import '../../widgets/arabic_text.dart';
import 'counter_widget.dart';

class DhikrCard extends StatelessWidget {
  const DhikrCard({
    super.key,
    required this.dhikr,
    required this.currentCount,
    required this.isFavorite,
    required this.onIncrement,
    required this.onReset,
    required this.onPlay,
    required this.onFavorite,
    required this.onShare,
  });

  final DhikrEntity dhikr;
  final int currentCount;
  final bool isFavorite;
  final VoidCallback onIncrement;
  final VoidCallback onReset;
  final VoidCallback onPlay;
  final VoidCallback onFavorite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final complete = currentCount >= dhikr.count;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: complete
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            child: Container(
              width: 4,
              decoration: const BoxDecoration(
                color: AppColors.lightGold,
                borderRadius: BorderRadiusDirectional.horizontal(
                  start: Radius.circular(8),
                ),
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              Get.toNamed(
                Routes.dhikrDetail,
                arguments: {
                  'categoryId': dhikr.categoryId,
                  'dhikrId': dhikr.id,
                },
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ArabicText(dhikr.text, scale: 0.95),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      CounterWidget(
                        current: currentCount,
                        total: dhikr.count,
                        onTap: onIncrement,
                        onReset: onReset,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          alignment: WrapAlignment.end,
                          children: [
                            _ActionButton(
                              tooltip: 'تشغيل',
                              icon: Icons.play_arrow_rounded,
                              onPressed: onPlay,
                            ),
                            _ActionButton(
                              tooltip: isFavorite
                                  ? 'إزالة من المفضلة'
                                  : 'أضف للمفضلة',
                              icon: isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFavorite ? Colors.redAccent : null,
                              onPressed: onFavorite,
                            ),
                            _ActionButton(
                              tooltip: 'مشاركة',
                              icon: Icons.ios_share_rounded,
                              onPressed: onShare,
                            ),
                            _ActionButton(
                              tooltip: 'إعادة العد',
                              icon: Icons.restart_alt_rounded,
                              onPressed: onReset,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(
                            context,
                          ).colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '× ${dhikr.count.toArabicString()}',
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: color),
    );
  }
}
