import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../features/settings/domain/entities/settings_entity.dart';
import '../../data/local/hive_boxes.dart';
import '../../data/models/settings_model.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en')) {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      final model = box.get('user_settings');
      if (model != null) {
        state = Locale(model.language ?? 'ar');
      }
    } catch (e) {
      state = const Locale('en');
    }
  }

  Future<void> setLocale(String languageCode) async {
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      var model = box.get('user_settings');

      // Create default settings if not exists
      if (model == null) {
        model = SettingsModel(
          language: languageCode,
          currency: 'YER',
          themeMode: 'system',
          notificationsEnabled: true,
          dailyReminderEnabled: false,
          budgetAlertsEnabled: true,
          weeklyReportEnabled: true,
          pinEnabled: false,
          biometricEnabled: false,
          voiceLocale: '',
          appLockEnabled: false,
          voiceSensitivity: 0,
        );
      } else {
        model = SettingsModel(
          language: languageCode,
          currency: model.currency,
          themeMode: model.themeMode,
          notificationsEnabled: model.notificationsEnabled,
          dailyReminderEnabled: model.dailyReminderEnabled,
          budgetAlertsEnabled: model.budgetAlertsEnabled,
          weeklyReportEnabled: model.weeklyReportEnabled,
          pinEnabled: model.pinEnabled,
          biometricEnabled: model.biometricEnabled,
          voiceLocale: '',
          appLockEnabled: false,
          voiceSensitivity: 0,
        );
      }

      await box.put('user_settings', model);
      state = Locale(languageCode);
    } catch (e) {
      state = Locale(languageCode);
    }
  }
}
