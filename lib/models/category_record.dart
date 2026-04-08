import 'package:hive_ce/hive.dart';

class CategoryRecord {
  const CategoryRecord({
    required this.id,
    required this.name,
    required this.isSeeded,
    required this.colorKey,
    required this.iconKey,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final bool isSeeded;
  final String colorKey;
  final String iconKey;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryRecord copyWith({
    String? id,
    String? name,
    bool? isSeeded,
    String? colorKey,
    String? iconKey,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      isSeeded: isSeeded ?? this.isSeeded,
      colorKey: colorKey ?? this.colorKey,
      iconKey: iconKey ?? this.iconKey,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'isSeeded': isSeeded,
      'colorKey': colorKey,
      'iconKey': iconKey,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory CategoryRecord.fromJson(Map<String, dynamic> json) {
    return CategoryRecord(
      id: json['id'] as String,
      name: json['name'] as String,
      isSeeded: json['isSeeded'] as bool? ?? false,
      colorKey: json['colorKey'] as String,
      iconKey: json['iconKey'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class CategoryRecordAdapter extends TypeAdapter<CategoryRecord> {
  @override
  final int typeId = 0;

  @override
  CategoryRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var index = 0; index < numOfFields; index++)
        reader.readByte(): reader.read(),
    };
    return CategoryRecord(
      id: fields[0] as String,
      name: fields[1] as String,
      isSeeded: fields[2] as bool,
      colorKey: fields[3] as String,
      iconKey: fields[4] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[6] as int),
    );
  }

  @override
  void write(BinaryWriter writer, CategoryRecord obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isSeeded)
      ..writeByte(3)
      ..write(obj.colorKey)
      ..writeByte(4)
      ..write(obj.iconKey)
      ..writeByte(5)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(6)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }
}

