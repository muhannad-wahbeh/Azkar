import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/audio_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/storage_service.dart';

class SettingsController extends GetxController {
  SettingsController(this._storage, this._notifications, this._audio);

  final StorageService _storage;
  final NotificationService _notifications;
  final AudioService _audio;

  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxDouble fontScale = 1.0.obs;
  final RxString fontFamily = 'Amiri'.obs;
  final RxBool notificationsEnabled = false.obs;
  final RxBool morningReminderEnabled = false.obs;
  final RxBool eveningReminderEnabled = false.obs;
  final Rx<TimeOfDay> morningTime = const TimeOfDay(hour: 6, minute: 0).obs;
  final Rx<TimeOfDay> eveningTime = const TimeOfDay(hour: 16, minute: 0).obs;
  final RxBool hapticEnabled = true.obs;
  final RxBool audioEnabled = true.obs;
  final RxBool autoplayEnabled = false.obs;
  final RxDouble playbackSpeed = 1.0.obs;
  final RxBool autoAdvance = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  void loadSettings() {
    themeMode.value = _storage.themeMode;
    fontScale.value = _storage.fontScale;
    fontFamily.value = _storage.fontFamily;
    notificationsEnabled.value = _storage.notificationsEnabled;
    morningReminderEnabled.value = _storage.morningReminderEnabled;
    eveningReminderEnabled.value = _storage.eveningReminderEnabled;
    morningTime.value = _storage.morningTime;
    eveningTime.value = _storage.eveningTime;
    hapticEnabled.value = _storage.hapticEnabled;
    audioEnabled.value = _storage.audioEnabled;
    autoplayEnabled.value = _storage.autoplayEnabled;
    playbackSpeed.value = _storage.playbackSpeed;
    autoAdvance.value = _storage.autoAdvance;
  }

  void setThemeMode(ThemeMode mode) {
    themeMode.value = mode;
    _storage.themeMode = mode;
    Get.changeThemeMode(mode);
  }

  void setFontScale(double value) {
    fontScale.value = value;
    _storage.fontScale = value;
  }

  void setFontFamily(String value) {
    fontFamily.value = value;
    _storage.fontFamily = value;
  }

  Future<void> setNotificationsEnabled(bool value) async {
    notificationsEnabled.value = value;
    _storage.notificationsEnabled = value;
    if (!value) {
      await _notifications.cancelAll();
      return;
    }
    await _rescheduleNotifications();
  }

  Future<void> setMorningReminderEnabled(bool value) async {
    morningReminderEnabled.value = value;
    _storage.morningReminderEnabled = value;
    await _rescheduleNotifications();
  }

  Future<void> setEveningReminderEnabled(bool value) async {
    eveningReminderEnabled.value = value;
    _storage.eveningReminderEnabled = value;
    await _rescheduleNotifications();
  }

  Future<void> setMorningTime(TimeOfDay value) async {
    morningTime.value = value;
    _storage.morningTime = value;
    await _rescheduleNotifications();
  }

  Future<void> setEveningTime(TimeOfDay value) async {
    eveningTime.value = value;
    _storage.eveningTime = value;
    await _rescheduleNotifications();
  }

  void setHapticEnabled(bool value) {
    hapticEnabled.value = value;
    _storage.hapticEnabled = value;
  }

  void setAudioEnabled(bool value) {
    audioEnabled.value = value;
    _storage.audioEnabled = value;
  }

  void setAutoplayEnabled(bool value) {
    autoplayEnabled.value = value;
    _storage.autoplayEnabled = value;
  }

  Future<void> setPlaybackSpeed(double value) async {
    playbackSpeed.value = value;
    _storage.playbackSpeed = value;
    await _audio.setPlaybackSpeed(value);
  }

  void setAutoAdvance(bool value) {
    autoAdvance.value = value;
    _storage.autoAdvance = value;
  }

  Future<void> _rescheduleNotifications() async {
    await _notifications.cancelAll();
    if (!notificationsEnabled.value) {
      return;
    }
    if (morningReminderEnabled.value) {
      await _notifications.scheduleMorningAdhkar(morningTime.value);
    }
    if (eveningReminderEnabled.value) {
      await _notifications.scheduleEveningAdhkar(eveningTime.value);
    }
  }
}
