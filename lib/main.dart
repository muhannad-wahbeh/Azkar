import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'app/app.dart';
import 'core/constants/hive_keys.dart';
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
  runApp(const AdhkarApp());
}
