import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/app.dart';
import 'core/constants/hive_keys.dart';
import 'core/services/notification_service.dart';
import 'core/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox<dynamic>(HiveKeys.settingsBox);
  await Hive.openBox<dynamic>(HiveKeys.favoritesBox);
  await Hive.openBox<dynamic>(HiveKeys.progressBox);
  await Hive.openBox<dynamic>(HiveKeys.recentSearchBox);
  tz.initializeTimeZones();
  Get.put<StorageService>(StorageService().init(), permanent: true);
  Get.put<NotificationService>(NotificationService(), permanent: true);
  await _rescheduleNotificationsIfNeeded();
  runApp(const AdhkarApp());
}

Future<void> _rescheduleNotificationsIfNeeded() async {
  final storage = Get.find<StorageService>();
  final notifications = Get.find<NotificationService>();

  if (!storage.notificationsEnabled) {
    return;
  }

  await notifications.init();
  if (storage.morningReminderEnabled) {
    await notifications.scheduleMorningAdhkar(storage.morningTime);
  }
  if (storage.eveningReminderEnabled) {
    await notifications.scheduleEveningAdhkar(storage.eveningTime);
  }
}
