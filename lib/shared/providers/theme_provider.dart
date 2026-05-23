import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../data/local/hive_boxes.dart';
import '../../data/models/settings_model.dart';

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});

class ThemeNotifier extends StateNotifier<ThemeMode> {
  ThemeNotifier() : super(ThemeMode.system) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      final model = box.get('user_settings');
      if (model != null) {
        state = _mapThemeMode(model.themeMode);
      }
    } catch (e) {
      state = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      final model = box.get('user_settings');
      if (model != null) {
        final updated = SettingsModel(
          language: model.language,
          currency: model.currency,
          themeMode: mode.name,
          notificationsEnabled: model.notificationsEnabled,
          dailyReminderEnabled: model.dailyReminderEnabled,
          budgetAlertsEnabled: model.budgetAlertsEnabled,
          weeklyReportEnabled: model.weeklyReportEnabled,
          pinEnabled: model.pinEnabled,
          biometricEnabled: model.biometricEnabled ?? false,
          voiceLocale: '',
          appLockEnabled: false,
          voiceSensitivity: 0,
        );
        await box.put('user_settings', updated);
      }
      state = _mapThemeMode(mode.name);
    } catch (e) {
      // Silent fail, keep current theme
    }
  }

  ThemeMode _mapThemeMode(String? mode) {
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'amoled':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
