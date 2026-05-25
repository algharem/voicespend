import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_entity.freezed.dart';

@freezed
class SettingsEntity with _$SettingsEntity {
  const factory SettingsEntity({
    @Default('en') String? language,
    @Default('YER') String? currency,
    @Default('system') String? themeMode,
    @Default(true) bool? notificationsEnabled,
    @Default(true) bool? dailyReminderEnabled,
    @Default(true) bool? budgetAlertsEnabled,
    @Default(true) bool? weeklyReportEnabled,
    @Default(false) bool? biometricEnabled,
    @Default(false) bool? pinEnabled,
    @Default(false) bool enableAiParsing,
  }) = _SettingsEntity;
// @freezed
// class SettingsEntity with _$SettingsEntity {
//   const factory SettingsEntity({
//     @Default('en') String language,
//     @Default('YER') String currency,
//     @Default('system') String themeMode,
//     @Default(true) bool notificationsEnabled,
//     @Default(true) bool dailyReminderEnabled,
//     @Default(true) bool budgetAlertsEnabled,
//     @Default(true) bool weeklyReportEnabled,
//     @Default(false) bool biometricEnabled,
//     @Default(false) bool pinEnabled,
//   }) = _SettingsEntity;
}

// SettingsEntity toEntity() {
//   return SettingsEntity(
//     language: language ?? 'en',
//     currency: currency ?? 'YER',
//     themeMode: themeMode ?? 'system',
//     notificationsEnabled: notificationsEnabled ?? true,
//     dailyReminderEnabled: dailyReminderEnabled ?? true,
//     budgetAlertsEnabled: budgetAlertsEnabled ?? true,
//     weeklyReportEnabled: weeklyReportEnabled ?? true,
//     biometricEnabled: biometricEnabled ?? false,
//     pinEnabled: pinEnabled ?? false,
//   );
// }
// import 'package:freezed_annotation/freezed_annotation.dart';

// part 'settings_entity.freezed.dart';

// @freezed
// class SettingsEntity with _$SettingsEntity {
//   const factory SettingsEntity({
//     @Default('en') String? language,
//     @Default('YER') String? currency,
//     @Default('system') String? themeMode,
//     @Default(true) bool? notificationsEnabled,
//     @Default(true) bool? dailyReminderEnabled,
//     @Default(true) bool? budgetAlertsEnabled,
//     @Default(true) bool? weeklyReportEnabled,
//     @Default(false) bool? biometricEnabled,
//     @Default(false) bool? pinEnabled,
//   }) = _SettingsEntity;
// }
