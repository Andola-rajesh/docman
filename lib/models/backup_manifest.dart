class BackupManifest {
  const BackupManifest({
    required this.schemaVersion,
    required this.exportedAt,
    required this.appVersion,
    required this.documentCount,
    required this.categoryCount,
  });

  final int schemaVersion;
  final DateTime exportedAt;
  final String appVersion;
  final int documentCount;
  final int categoryCount;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'schemaVersion': schemaVersion,
      'exportedAt': exportedAt.toIso8601String(),
      'appVersion': appVersion,
      'documentCount': documentCount,
      'categoryCount': categoryCount,
    };
  }

  factory BackupManifest.fromJson(Map<String, dynamic> json) {
    return BackupManifest(
      schemaVersion: json['schemaVersion'] as int,
      exportedAt: DateTime.parse(json['exportedAt'] as String),
      appVersion: json['appVersion'] as String,
      documentCount: json['documentCount'] as int,
      categoryCount: json['categoryCount'] as int,
    );
  }
}

