import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../../../data/local/hive_boxes.dart';
import '../../../../data/models/settings_model.dart';

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, SettingsEntity>(
        () => SettingsNotifier());

class SettingsNotifier extends AsyncNotifier<SettingsEntity> {
  @override
  Future<SettingsEntity> build() async {
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      final model = box.get('user_settings');
      if (model == null) {
        return const SettingsEntity();
      }
      return SettingsEntity(
        language: model.language,
        currency: model.currency,
        themeMode: model.themeMode,
        notificationsEnabled: model.notificationsEnabled,
        dailyReminderEnabled: model.dailyReminderEnabled,
        budgetAlertsEnabled: model.budgetAlertsEnabled,
        weeklyReportEnabled: model.weeklyReportEnabled,
        pinEnabled: model.pinEnabled,
        biometricEnabled: model.biometricEnabled,
        enableAiParsing: model.enableAiParsing ?? false,
      );
    } catch (e) {
      return const SettingsEntity();
    }
  }

  Future<void> updateSettings(SettingsEntity newSettings) async {
    state = const AsyncValue.loading();
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      final model = SettingsModel(
        language: newSettings.language,
        currency: newSettings.currency,
        themeMode: newSettings.themeMode,
        notificationsEnabled: newSettings.notificationsEnabled,
        dailyReminderEnabled: newSettings.dailyReminderEnabled,
        budgetAlertsEnabled: newSettings.budgetAlertsEnabled,
        weeklyReportEnabled: newSettings.weeklyReportEnabled,
        pinEnabled: newSettings.pinEnabled,
        biometricEnabled: newSettings.biometricEnabled,
        enableAiParsing: newSettings.enableAiParsing,
      );
      await box.put('user_settings', model);
      state = AsyncValue.data(newSettings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateTheme(String themeMode) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(themeMode: themeMode));
  }

  Future<void> updateLanguage(String language) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(language: language));
  }

  Future<void> updateCurrency(String currency) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(currency: currency));
  }

  Future<void> updateNotifications(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(notificationsEnabled: enabled));
  }

  Future<void> updateDailyReminder(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(dailyReminderEnabled: enabled));
  }

  Future<void> updateBudgetAlerts(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(budgetAlertsEnabled: enabled));
  }

  Future<void> updateWeeklyReport(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(weeklyReportEnabled: enabled));
  }

  Future<void> updatePinEnabled(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(pinEnabled: enabled));
  }

  Future<void> updateBiometricEnabled(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(biometricEnabled: enabled));
  }

  Future<void> updateAiParsing(bool enabled) async {
    final current = state.value;
    if (current == null) return;
    await updateSettings(current.copyWith(enableAiParsing: enabled));
  }

  Future<void> reset() async {
    state = const AsyncValue.loading();
    try {
      final box = Hive.box<SettingsModel>(HiveBoxes.settings);
      await box.delete('user_settings');
      state = AsyncValue.data(const SettingsEntity());
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
