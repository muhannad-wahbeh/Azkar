import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/routes/app_routes.dart';

class NotificationService extends GetxService {
  static const _channelId = 'adhkar_reminders';
  static const _channelName = 'تذكير الأذكار';

  // فئة أذكار الصباح والمساء
  static const int morningCategoryId = 1;
  static const int eveningCategoryId = 1;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    if (_initialized) {
      return;
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _notifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final categoryId = int.tryParse(response.payload ?? '');
        if (categoryId != null) {
          Get.toNamed(Routes.adhkarList, arguments: categoryId);
        }
      },
    );

    _initialized = true;
  }

  /// يطلب إذن الإشعارات على Android و iOS. يرجع true إذا منح المستخدم الإذن.
  Future<bool> requestPermission() async {
    await init();

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final androidGranted = await androidPlugin?.requestNotificationsPermission();

    final iOSPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    final iOSGranted = await iOSPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    return androidGranted ?? iOSGranted ?? false;
  }

  Future<bool> canScheduleExactNotifications() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    return await androidPlugin?.canScheduleExactNotifications() ?? true;
  }

  Future<void> scheduleMorningAdhkar(TimeOfDay time) async {
    return _scheduleDaily(
      id: 1,
      time: time,
      title: 'أذكار الصباح',
      body: 'حافظ على أذكار الصباح - أذكاري',
      categoryId: morningCategoryId,
    );
  }

  Future<void> scheduleEveningAdhkar(TimeOfDay time) async {
    return _scheduleDaily(
      id: 2,
      time: time,
      title: 'أذكار المساء',
      body: 'لا تنس أذكار المساء - أذكاري',
      categoryId: eveningCategoryId,
    );
  }

  Future<void> cancelAll() => _notifications.cancelAll();

  Future<void> _scheduleDaily({
    required int id,
    required TimeOfDay time,
    required String title,
    required String body,
    required int categoryId,
  }) async {
    if (!await canScheduleExactNotifications()) {
      return;
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: 'تنبيهات يومية لأذكار الصباح والمساء',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextInstance(time),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: categoryId.toString(),
    );
  }

  tz.TZDateTime _nextInstance(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
