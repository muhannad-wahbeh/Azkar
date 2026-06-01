import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../widgets/geometric_pattern_widget.dart';
import 'splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  SplashController get controller => Get.find<SplashController>();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _fade = CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.03, 0.12, curve: Curves.easeOutCubic),
    );
    _scale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0, 0.08, curve: Curves.elasticOut),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: [
              AppColors.lightPrimaryGreenLight,
              AppColors.lightPrimaryGreen,
              Color(0xFF09291D),
            ],
          ),
        ),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (_, child) {
                return Transform.rotate(
                  angle: _animationController.value * math.pi * 2,
                  child: Transform.scale(scale: _scale.value, child: child),
                );
              },
              child: const GeometricPatternWidget(
                color: AppColors.lightGoldLight,
                opacity: 0.13,
                cellSize: 86,
              ),
            ),
            Center(
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.nightlight_round,
                      color: AppColors.lightGoldLight.withValues(alpha: 0.9),
                      size: 58,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'حصن المسلم',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 46,
                        fontWeight: FontWeight.w700,
                        color: AppColors.lightGoldLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'أذكار وأدعية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Obx(() {
                      if (controller.error.value.isEmpty) {
                        return const SizedBox(height: 28);
                      }
                      return Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          controller.error.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
