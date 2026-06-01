import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/extensions/string_extensions.dart';
import 'settings_controller.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final content = Obx(
      () => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (embedded)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'الإعدادات',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          _Section(
            title: 'المظهر',
            children: [
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded),
                    label: Text('النظام'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded),
                    label: Text('فاتح'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded),
                    label: Text('داكن'),
                  ),
                ],
                selected: {controller.themeMode.value},
                onSelectionChanged: (value) =>
                    controller.setThemeMode(value.first),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('حجم الخط'),
                subtitle: Slider(
                  min: 0.85,
                  max: 1.35,
                  divisions: 5,
                  value: controller.fontScale.value,
                  label:
                      '${(controller.fontScale.value * 100).round().toArabicString()}٪',
                  onChanged: controller.setFontScale,
                ),
              ),
              DropdownButtonFormField<String>(
                initialValue: controller.fontFamily.value,
                decoration: const InputDecoration(labelText: 'خط النص العربي'),
                items: const [
                  DropdownMenuItem(value: 'Amiri', child: Text('Amiri')),
                  DropdownMenuItem(value: 'Cairo', child: Text('Cairo')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    controller.setFontFamily(value);
                  }
                },
              ),
            ],
          ),
          _Section(
            title: 'التنبيهات',
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل التنبيهات'),
                value: controller.notificationsEnabled.value,
                onChanged: controller.setNotificationsEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تذكير الصباح'),
                subtitle: Text(_formatTime(controller.morningTime.value)),
                value: controller.morningReminderEnabled.value,
                onChanged: controller.setMorningReminderEnabled,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.wb_sunny_rounded),
                title: const Text('وقت أذكار الصباح'),
                trailing: Text(_formatTime(controller.morningTime.value)),
                onTap: () => _pickTime(
                  context,
                  controller.morningTime.value,
                  controller.setMorningTime,
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تذكير المساء'),
                subtitle: Text(_formatTime(controller.eveningTime.value)),
                value: controller.eveningReminderEnabled.value,
                onChanged: controller.setEveningReminderEnabled,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.nights_stay_rounded),
                title: const Text('وقت أذكار المساء'),
                trailing: Text(_formatTime(controller.eveningTime.value)),
                onTap: () => _pickTime(
                  context,
                  controller.eveningTime.value,
                  controller.setEveningTime,
                ),
              ),
            ],
          ),
          _Section(
            title: 'الصوت والعداد',
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل الصوت'),
                value: controller.audioEnabled.value,
                onChanged: controller.setAudioEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تشغيل تلقائي'),
                value: controller.autoplayEnabled.value,
                onChanged: controller.setAutoplayEnabled,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('سرعة التشغيل'),
                subtitle: SegmentedButton<double>(
                  segments: const [
                    ButtonSegment(value: 0.75, label: Text('٠٫٧٥')),
                    ButtonSegment(value: 1.0, label: Text('١')),
                    ButtonSegment(value: 1.25, label: Text('١٫٢٥')),
                  ],
                  selected: {controller.playbackSpeed.value},
                  onSelectionChanged: (value) =>
                      controller.setPlaybackSpeed(value.first),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('الاهتزاز عند العد'),
                value: controller.hapticEnabled.value,
                onChanged: controller.setHapticEnabled,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('انتقال تلقائي بعد الاكتمال'),
                value: controller.autoAdvance.value,
                onChanged: controller.setAutoAdvance,
              ),
            ],
          ),
          _Section(
            title: 'حول التطبيق',
            children: const [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.menu_book_rounded),
                title: Text('حصن المسلم'),
                subtitle: Text('تطبيق أذكار يعمل دون اتصال بالإنترنت'),
              ),
            ],
          ),
        ],
      ),
    );

    if (embedded) {
      return SafeArea(child: content);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'الإعدادات',
          style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800),
        ),
      ),
      body: content,
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay initial,
    Future<void> Function(TimeOfDay) onPicked,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) {
      await onPicked(picked);
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toArabicString().padLeft(2, '٠');
    final minute = time.minute.toArabicString().padLeft(2, '٠');
    return '$hour:$minute';
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Column(children: children),
            ),
          ),
        ],
      ),
    );
  }
}
