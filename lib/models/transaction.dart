enum TxType { income, expense }

class Category {
  final String name;
  final String emoji;
  final TxType type;
  const Category(this.name, this.emoji, this.type);
}

const kExpenseCategories = [
  Category('Food',          '🍔', TxType.expense),
  Category('Transport',     '🚗', TxType.expense),
  Category('Shopping',      '🛍️', TxType.expense),
  Category('Bills',         '⚡', TxType.expense),
  Category('Entertainment', '🎬', TxType.expense),
  Category('Health',        '🏥', TxType.expense),
  Category('Travel',        '✈️', TxType.expense),
  Category('Education',     '📚', TxType.expense),
  Category('Fuel',          '⛽', TxType.expense),
  Category('Other',         '📦', TxType.expense),
];

const kIncomeCategories = [
  Category('Salary',     '💰', TxType.income),
  Category('Business',   '💼', TxType.income),
  Category('Investment', '📈', TxType.income),
  Category('Freelance',  '💻', TxType.income),
  Category('Gift',       '🎁', TxType.income),
  Category('Other',      '💵', TxType.income),
];

Category? findCategory(String name) {
  for (final c in [...kExpenseCategories, ...kIncomeCategories]) {
    if (c.name == name) return c;
  }
  return null;
}

class AppTransaction {
  final String id;
  final double amount;
  final String category;
  final TxType type;
  final String? note;
  final DateTime date;
  final String paymentMethod;

  const AppTransaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.type,
    this.note,
    required this.date,
    this.paymentMethod = 'Cash',
  });

  bool get isExpense => type == TxType.expense;
  bool get isIncome  => type == TxType.income;

  AppTransaction copyWith({double? amount, String? category, TxType? type, String? note, DateTime? date, String? paymentMethod}) {
    return AppTransaction(
      id: id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      type: type ?? this.type,
      note: note ?? this.note,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
    );
  }
}
