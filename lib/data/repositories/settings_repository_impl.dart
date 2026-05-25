import 'package:hive_ce/hive_ce.dart';
import 'package:injectable/injectable.dart';
import '../../core/errors/exceptions.dart';
import '../../core/utils/app_logger.dart';
import '../../features/settings/domain/entities/settings_entity.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../local/hive_boxes.dart';
import '../models/settings_model.dart';

@Injectable(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  late final Box<SettingsModel> _settingsBox;

  SettingsRepositoryImpl() {
    _settingsBox = Hive.box<SettingsModel>(HiveBoxes.settings);
  }

  @override
  Future<SettingsEntity> getSettings() async {
    try {
      final model = _settingsBox.get('user_settings');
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
      );
    } catch (e, stack) {
      AppLogger.e('Failed to get settings', e, stack);
      return const SettingsEntity();
    }
  }

  @override
  Future<void> saveSettings(SettingsEntity settings) async {
    try {
      final model = SettingsModel(
        language: settings.language,
        currency: settings.currency,
        themeMode: settings.themeMode,
        notificationsEnabled: settings.notificationsEnabled,
        dailyReminderEnabled: settings.dailyReminderEnabled,
        budgetAlertsEnabled: settings.budgetAlertsEnabled,
        weeklyReportEnabled: settings.weeklyReportEnabled,
        pinEnabled: settings.pinEnabled,
        biometricEnabled: settings.biometricEnabled,
      );
      await _settingsBox.put('user_settings', model);
      AppLogger.i('Settings saved');
    } catch (e, stack) {
      AppLogger.e('Failed to save settings', e, stack);
      rethrow;
    }
  }

  @override
  Future<void> resetSettings() async {
    try {
      await _settingsBox.delete('user_settings');
      AppLogger.i('Settings reset to defaults');
    } catch (e, stack) {
      AppLogger.e('Failed to reset settings', e, stack);
      rethrow;
    }
  }
}
