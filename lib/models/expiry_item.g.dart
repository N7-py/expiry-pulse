// GENERATED CODE - DO NOT MODIFY BY HAND
// Run: flutter pub run build_runner build

part of 'expiry_item.dart';

class ItemCategoryAdapter extends TypeAdapter<ItemCategory> {
  @override
  final int typeId = 0;

  @override
  ItemCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ItemCategory.food;
      case 1:
        return ItemCategory.subscription;
      case 2:
        return ItemCategory.document;
      default:
        return ItemCategory.food;
    }
  }

  @override
  void write(BinaryWriter writer, ItemCategory obj) {
    switch (obj) {
      case ItemCategory.food:
        writer.writeByte(0);
        break;
      case ItemCategory.subscription:
        writer.writeByte(1);
        break;
      case ItemCategory.document:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ExpiryItemAdapter extends TypeAdapter<ExpiryItem> {
  @override
  final int typeId = 1;

  @override
  ExpiryItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExpiryItem(
      id: fields[0] as String,
      name: fields[1] as String,
      expiryDate: fields[2] as DateTime,
      category: fields[3] as ItemCategory,
      price: fields[4] as double?,
      notes: fields[5] as String?,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ExpiryItem obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.expiryDate)
      ..writeByte(3)
      ..write(obj.category)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExpiryItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
