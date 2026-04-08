class DocumentFilter {
  const DocumentFilter({
    this.categoryId,
    this.startDate,
    this.endDate,
  });

  final String? categoryId;
  final DateTime? startDate;
  final DateTime? endDate;

  bool get isEmpty =>
      categoryId == null && startDate == null && endDate == null;

  DocumentFilter copyWith({
    String? categoryId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearCategory = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    return DocumentFilter(
      categoryId: clearCategory ? null : categoryId ?? this.categoryId,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
    );
  }
}

