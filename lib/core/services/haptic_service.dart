import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

import 'storage_service.dart';

class HapticService extends GetxService {
  StorageService get _storage => Get.find<StorageService>();

  Future<void> lightImpact() async {
    if (!_storage.hapticEnabled) {
      return;
    }
    await HapticFeedback.lightImpact();
  }

  Future<void> success() async {
    if (!_storage.hapticEnabled) {
      return;
    }
    await HapticFeedback.mediumImpact();
    if (await Vibration.hasVibrator()) {
      await Vibration.vibrate(duration: 60, amplitude: 90);
    }
  }
}
