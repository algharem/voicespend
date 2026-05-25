// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 3;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      language: fields[0] as String?,
      currency: fields[1] as String?,
      themeMode: fields[2] as String?,
      notificationsEnabled: fields[3] as bool?,
      dailyReminderEnabled: fields[4] as bool?,
      budgetAlertsEnabled: fields[5] as bool?,
      weeklyReportEnabled: fields[6] as bool?,
      biometricEnabled: fields[7] as bool?,
      pinEnabled: fields[8] as bool?,
      enableAiParsing: fields[9] as bool?,
      voiceLocale: fields[11] as String?,
      appLockEnabled: fields[12] as bool?,
      voiceSensitivity: fields[13] as int?,
    )..monthlyBudget = fields[10] as double?;
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.language)
      ..writeByte(1)
      ..write(obj.currency)
      ..writeByte(2)
      ..write(obj.themeMode)
      ..writeByte(3)
      ..write(obj.notificationsEnabled)
      ..writeByte(4)
      ..write(obj.dailyReminderEnabled)
      ..writeByte(5)
      ..write(obj.budgetAlertsEnabled)
      ..writeByte(6)
      ..write(obj.weeklyReportEnabled)
      ..writeByte(7)
      ..write(obj.biometricEnabled)
      ..writeByte(8)
      ..write(obj.pinEnabled)
      ..writeByte(9)
      ..write(obj.enableAiParsing)
      ..writeByte(10)
      ..write(obj.monthlyBudget)
      ..writeByte(11)
      ..write(obj.voiceLocale)
      ..writeByte(12)
      ..write(obj.appLockEnabled)
      ..writeByte(13)
      ..write(obj.voiceSensitivity);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
