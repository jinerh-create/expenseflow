class Budget {
  final String id;
  final String category;
  final double limit;
  final int month;
  final int year;

  const Budget({
    required this.id,
    required this.category,
    required this.limit,
    required this.month,
    required this.year,
  });

  Budget copyWith({double? limit}) => Budget(id: id, category: category, limit: limit ?? this.limit, month: month, year: year);
}
