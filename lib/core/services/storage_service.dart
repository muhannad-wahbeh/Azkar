import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../constants/hive_keys.dart';

class StorageService extends GetxService {
  late final Box<dynamic> _settingsBox;
  late final Box<dynamic> _favoritesBox;
  late final Box<dynamic> _progressBox;
  late final Box<dynamic> _searchBox;

  StorageService init() {
    _settingsBox = Hive.box<dynamic>(HiveKeys.settingsBox);
    _favoritesBox = Hive.box<dynamic>(HiveKeys.favoritesBox);
    _progressBox = Hive.box<dynamic>(HiveKeys.progressBox);
    _searchBox = Hive.box<dynamic>(HiveKeys.recentSearchBox);
    return this;
  }

  ThemeMode get themeMode {
    final value = _settingsBox.get(HiveKeys.themeMode, defaultValue: 'system');
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  set themeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    _settingsBox.put(HiveKeys.themeMode, value);
  }

  double get fontScale {
    return (_settingsBox.get(HiveKeys.fontScale, defaultValue: 1.0) as num)
        .toDouble();
  }

  set fontScale(double value) => _settingsBox.put(HiveKeys.fontScale, value);

  String get fontFamily {
    return _settingsBox
        .get(HiveKeys.fontFamily, defaultValue: 'Amiri')
        .toString();
  }

  set fontFamily(String value) => _settingsBox.put(HiveKeys.fontFamily, value);

  bool get notificationsEnabled {
    return _settingsBox.get(HiveKeys.notificationsEnabled, defaultValue: false)
        as bool;
  }

  set notificationsEnabled(bool value) {
    _settingsBox.put(HiveKeys.notificationsEnabled, value);
  }

  bool get morningReminderEnabled {
    return _settingsBox.get(
          HiveKeys.morningReminderEnabled,
          defaultValue: false,
        )
        as bool;
  }

  set morningReminderEnabled(bool value) {
    _settingsBox.put(HiveKeys.morningReminderEnabled, value);
  }

  bool get eveningReminderEnabled {
    return _settingsBox.get(
          HiveKeys.eveningReminderEnabled,
          defaultValue: false,
        )
        as bool;
  }

  set eveningReminderEnabled(bool value) {
    _settingsBox.put(HiveKeys.eveningReminderEnabled, value);
  }

  TimeOfDay get morningTime =>
      _readTime(HiveKeys.morningTime, const TimeOfDay(hour: 6, minute: 0));

  set morningTime(TimeOfDay value) =>
      _settingsBox.put(HiveKeys.morningTime, _formatTime(value));

  TimeOfDay get eveningTime =>
      _readTime(HiveKeys.eveningTime, const TimeOfDay(hour: 16, minute: 0));

  set eveningTime(TimeOfDay value) =>
      _settingsBox.put(HiveKeys.eveningTime, _formatTime(value));

  bool get hapticEnabled {
    return _settingsBox.get(HiveKeys.hapticEnabled, defaultValue: true) as bool;
  }

  set hapticEnabled(bool value) =>
      _settingsBox.put(HiveKeys.hapticEnabled, value);

  bool get audioEnabled {
    return _settingsBox.get(HiveKeys.audioEnabled, defaultValue: true) as bool;
  }

  set audioEnabled(bool value) =>
      _settingsBox.put(HiveKeys.audioEnabled, value);

  bool get autoplayEnabled {
    return _settingsBox.get(HiveKeys.autoplayEnabled, defaultValue: false)
        as bool;
  }

  set autoplayEnabled(bool value) =>
      _settingsBox.put(HiveKeys.autoplayEnabled, value);

  double get playbackSpeed {
    return (_settingsBox.get(HiveKeys.playbackSpeed, defaultValue: 1.0) as num)
        .toDouble();
  }

  set playbackSpeed(double value) =>
      _settingsBox.put(HiveKeys.playbackSpeed, value);

  bool get autoAdvance {
    return _settingsBox.get(HiveKeys.autoAdvance, defaultValue: false) as bool;
  }

  set autoAdvance(bool value) => _settingsBox.put(HiveKeys.autoAdvance, value);

  bool isFavorite(int categoryId, int dhikrId) {
    return _favoritesBox.get(_key(categoryId, dhikrId), defaultValue: false)
        as bool;
  }

  Future<bool> toggleFavorite(int categoryId, int dhikrId) async {
    final key = _key(categoryId, dhikrId);
    final next = !isFavorite(categoryId, dhikrId);
    if (next) {
      await _favoritesBox.put(key, true);
    } else {
      await _favoritesBox.delete(key);
    }
    return next;
  }

  List<String> getAllFavoriteKeys() {
    return _favoritesBox.keys
        .map((key) => key.toString())
        .toList(growable: false);
  }

  int getProgress(int categoryId, int dhikrId) {
    return (_progressBox.get(_key(categoryId, dhikrId), defaultValue: 0) as num)
        .toInt();
  }

  Future<void> saveProgress(int categoryId, int dhikrId, int count) {
    return _progressBox.put(_key(categoryId, dhikrId), count);
  }

  Future<void> resetProgress(int categoryId, int dhikrId) {
    return _progressBox.delete(_key(categoryId, dhikrId));
  }

  Future<void> resetAllProgress(int categoryId) async {
    final prefix = '${categoryId}_';
    final keys = _progressBox.keys
        .where((key) => key.toString().startsWith(prefix))
        .toList();
    await _progressBox.deleteAll(keys);
  }

  List<String> getRecentSearches() {
    return _searchBox.values
        .map((value) => value.toString())
        .toList(growable: false)
        .reversed
        .toList();
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final existing = getRecentSearches()
        .where((item) => item != trimmed)
        .toList();
    final values = [trimmed, ...existing].take(8).toList(growable: false);
    await _searchBox.clear();
    for (var index = 0; index < values.length; index++) {
      await _searchBox.put(index, values[index]);
    }
  }

  TimeOfDay _readTime(String key, TimeOfDay fallback) {
    final value = _settingsBox
        .get(key, defaultValue: _formatTime(fallback))
        .toString();
    final parts = value.split(':');
    if (parts.length != 2) {
      return fallback;
    }
    return TimeOfDay(
      hour: int.tryParse(parts.first) ?? fallback.hour,
      minute: int.tryParse(parts.last) ?? fallback.minute,
    );
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _key(int categoryId, int dhikrId) => '${categoryId}_$dhikrId';
}
