import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../domain/entities/category_entity.dart';
import '../../widgets/geometric_pattern_widget.dart';

class FeaturedBanner extends StatelessWidget {
  const FeaturedBanner({
    super.key,
    required this.category,
    required this.onStart,
  });

  final CategoryEntity category;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 142,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: const LinearGradient(
          colors: [
            AppColors.lightPrimaryGreen,
            AppColors.lightPrimaryGreenLight,
          ],
        ),
      ),
      child: Stack(
        children: [
          const GeometricPatternWidget(
            color: AppColors.lightGoldLight,
            opacity: 0.1,
            cellSize: 58,
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.category,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${category.dhikrCount.toArabicString()} ذكرا',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w700,
                    color: AppColors.lightGoldLight,
                  ),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: onStart,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('ابدأ الآن'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lightGoldLight,
                    foregroundColor: AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
