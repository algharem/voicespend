// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ExpenseModelAdapter extends TypeAdapter<ExpenseModel> {
  @override
  final int typeId = 0;

  @override
  ExpenseModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExpenseModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      currency: fields[2] as String,
      categoryId: fields[3] as String,
      description: fields[4] as String,
      expenseDate: fields[5] as DateTime,
      createdAt: fields[6] as DateTime,
      familyMemberId: fields[7] as String?,
      merchantName: fields[8] as String?,
      voiceTranscript: fields[9] as String?,
      isSynced: fields[10] as bool,
      tags: (fields[11] as List?)?.cast<String>(),
      transactionType: fields[12] as TransactionType,
      walletId: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ExpenseModel obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.currency)
      ..writeByte(3)
      ..write(obj.categoryId)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.expenseDate)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.familyMemberId)
      ..writeByte(8)
      ..write(obj.merchantName)
      ..writeByte(9)
      ..write(obj.voiceTranscript)
      ..writeByte(10)
      ..write(obj.isSynced)
      ..writeByte(11)
      ..write(obj.tags)
      ..writeByte(12)
      ..write(obj.transactionType)
      ..writeByte(13)
      ..write(obj.walletId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpenseModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
