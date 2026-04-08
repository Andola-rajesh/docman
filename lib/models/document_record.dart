import 'package:hive_ce/hive.dart';

class DocumentRecord {
  const DocumentRecord({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.documentDate,
    required this.notes,
    required this.tags,
    required this.pagePaths,
    required this.thumbPaths,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String categoryId;
  final DateTime documentDate;
  final String notes;
  final List<String> tags;
  final List<String> pagePaths;
  final List<String> thumbPaths;
  final DateTime createdAt;
  final DateTime updatedAt;

  DocumentRecord copyWith({
    String? id,
    String? title,
    String? categoryId,
    DateTime? documentDate,
    String? notes,
    List<String>? tags,
    List<String>? pagePaths,
    List<String>? thumbPaths,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DocumentRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      documentDate: documentDate ?? this.documentDate,
      notes: notes ?? this.notes,
      tags: tags ?? this.tags,
      pagePaths: pagePaths ?? this.pagePaths,
      thumbPaths: thumbPaths ?? this.thumbPaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'categoryId': categoryId,
      'documentDate': documentDate.toIso8601String(),
      'notes': notes,
      'tags': tags,
      'pagePaths': pagePaths,
      'thumbPaths': thumbPaths,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DocumentRecord.fromJson(Map<String, dynamic> json) {
    return DocumentRecord(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      documentDate: DateTime.parse(json['documentDate'] as String),
      notes: json['notes'] as String? ?? '',
      tags: List<String>.from(json['tags'] as List<dynamic>? ?? const []),
      pagePaths: List<String>.from(
        json['pagePaths'] as List<dynamic>? ?? const [],
      ),
      thumbPaths: List<String>.from(
        json['thumbPaths'] as List<dynamic>? ?? const [],
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class DocumentRecordAdapter extends TypeAdapter<DocumentRecord> {
  @override
  final int typeId = 1;

  @override
  DocumentRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (var index = 0; index < numOfFields; index++)
        reader.readByte(): reader.read(),
    };

    return DocumentRecord(
      id: fields[0] as String,
      title: fields[1] as String,
      categoryId: fields[2] as String,
      documentDate: DateTime.fromMillisecondsSinceEpoch(fields[3] as int),
      notes: fields[4] as String,
      tags: (fields[5] as List).cast<String>(),
      pagePaths: (fields[6] as List).cast<String>(),
      thumbPaths: (fields[7] as List).cast<String>(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[8] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(fields[9] as int),
    );
  }

  @override
  void write(BinaryWriter writer, DocumentRecord obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.categoryId)
      ..writeByte(3)
      ..write(obj.documentDate.millisecondsSinceEpoch)
      ..writeByte(4)
      ..write(obj.notes)
      ..writeByte(5)
      ..write(obj.tags)
      ..writeByte(6)
      ..write(obj.pagePaths)
      ..writeByte(7)
      ..write(obj.thumbPaths)
      ..writeByte(8)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(9)
      ..write(obj.updatedAt.millisecondsSinceEpoch);
  }
}

