import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/routes/app_routes.dart';

class NotificationService extends GetxService {
  static const _channelId = 'adhkar_reminders';
  static const _channelName = 'تذكير الأذكار';

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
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

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleMorningAdhkar(TimeOfDay time) {
    return _scheduleDaily(
      id: 1,
      time: time,
      title: 'أذكار الصباح',
      body: 'حافظ على أذكار الصباح - حصن المسلم',
      categoryId: 1,
    );
  }

  Future<void> scheduleEveningAdhkar(TimeOfDay time) {
    return _scheduleDaily(
      id: 2,
      time: time,
      title: 'أذكار المساء',
      body: 'لا تنس أذكار المساء - حصن المسلم',
      categoryId: 1,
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
