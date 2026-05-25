import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 3)
class SettingsModel extends HiveObject {
  @HiveField(0)
  String? language;
  @HiveField(1)
  String? currency;
  @HiveField(2)
  String? themeMode;
  @HiveField(3)
  bool? notificationsEnabled;
  @HiveField(4)
  bool? dailyReminderEnabled;
  @HiveField(5)
  bool? budgetAlertsEnabled;
  @HiveField(6)
  bool? weeklyReportEnabled;
  @HiveField(7)
  bool? biometricEnabled;
  @HiveField(8)
  bool? pinEnabled;

  @HiveField(9)
  bool? enableAiParsing;

  @HiveField(10)
  double? monthlyBudget;

  @HiveField(11)
  String? voiceLocale;

  @HiveField(12)
  bool? appLockEnabled;

  @HiveField(13)
  int? voiceSensitivity;

  SettingsModel({
    this.language = 'en',
    this.currency = 'YER',
    this.themeMode = 'system',
    this.notificationsEnabled = true,
    this.dailyReminderEnabled = true,
    this.budgetAlertsEnabled = true,
    this.weeklyReportEnabled = true,
    this.biometricEnabled = false,
    this.pinEnabled = false,
    this.enableAiParsing = false,
    this.voiceLocale = 'ar',
    this.appLockEnabled = false,
    this.voiceSensitivity = 5,
  });

  // SettingsModel({
  //   this.language = 'en',
  // });

  AppThemeMode get appThemeMode => AppThemeMode.values.firstWhere(
        (e) => e.name == (themeMode ?? 'system'),
        orElse: () => AppThemeMode.system,
      );
}

// @HiveType(typeId: 3)
// class SettingsModel extends HiveObject {
//   @HiveField(0)
//   String language;

//   @HiveField(1)
//   String currency;

//   @HiveField(2)
//   String themeMode;

//   @HiveField(3)
//   bool notificationsEnabled;

//   @HiveField(4)
//   bool dailyReminderEnabled;

//   @HiveField(5)
//   bool budgetAlertsEnabled;

//   @HiveField(6)
//   bool weeklyReportEnabled;

//   @HiveField(7)
//   bool biometricEnabled;

//   @HiveField(8)
//   bool pinEnabled;

//   // NEW FIELDS

//   @HiveField(9)
//   double monthlyBudget;

//   @HiveField(10)
//   String voiceLocale;

//   @HiveField(11)
//   bool appLockEnabled;

//   @HiveField(12)
//   int voiceSensitivity;

//   SettingsModel({
//     this.language = 'en',
//     this.currency = 'YER',
//     this.themeMode = 'system',
//     this.notificationsEnabled = true,
//     this.dailyReminderEnabled = true,
//     this.budgetAlertsEnabled = true,
//     this.weeklyReportEnabled = true,
//     this.biometricEnabled = false,
//     this.pinEnabled = false,
//     this.monthlyBudget = 0.0,
//     this.voiceLocale = 'ar',
//     this.appLockEnabled = false,
//     this.voiceSensitivity = 5,
//   });

//   AppThemeMode get appThemeMode => AppThemeMode.values.firstWhere(
//         (e) => e.name == themeMode,
//         orElse: () => AppThemeMode.system,
//       );
// }
