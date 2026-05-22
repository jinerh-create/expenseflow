import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

const _uuid = Uuid();

final _now = DateTime.now();
DateTime _d(int daysAgo, {int hour = 12}) => DateTime(_now.year, _now.month, _now.day - daysAgo, hour);

final _demoTransactions = <AppTransaction>[
  AppTransaction(id: 't1',  amount: 2500,  category: 'Salary',        type: TxType.income,  note: 'Monthly salary',        date: _d(1),  paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't2',  amount: 45.50, category: 'Food',          type: TxType.expense, note: 'Lunch at restaurant',   date: _d(0),  paymentMethod: 'Card'),
  AppTransaction(id: 't3',  amount: 12.00, category: 'Transport',     type: TxType.expense, note: 'Taxi',                  date: _d(0),  paymentMethod: 'Cash'),
  AppTransaction(id: 't4',  amount: 89.99, category: 'Shopping',      type: TxType.expense, note: 'New shoes',             date: _d(1),  paymentMethod: 'Card'),
  AppTransaction(id: 't5',  amount: 15.00, category: 'Entertainment', type: TxType.expense, note: 'Netflix subscription',  date: _d(2),  paymentMethod: 'Card'),
  AppTransaction(id: 't6',  amount: 200,   category: 'Freelance',     type: TxType.income,  note: 'Design project',        date: _d(3),  paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't7',  amount: 35.00, category: 'Food',          type: TxType.expense, note: 'Grocery shopping',      date: _d(3),  paymentMethod: 'Card'),
  AppTransaction(id: 't8',  amount: 120,   category: 'Bills',         type: TxType.expense, note: 'Electricity bill',      date: _d(4),  paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't9',  amount: 55.00, category: 'Health',        type: TxType.expense, note: 'Pharmacy',              date: _d(5),  paymentMethod: 'Cash'),
  AppTransaction(id: 't10', amount: 320,   category: 'Investment',    type: TxType.income,  note: 'Dividend payout',       date: _d(5),  paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't11', amount: 18.00, category: 'Food',          type: TxType.expense, note: 'Coffee & snacks',       date: _d(6),  paymentMethod: 'Cash'),
  AppTransaction(id: 't12', amount: 50.00, category: 'Fuel',          type: TxType.expense, note: 'Petrol',                date: _d(7),  paymentMethod: 'Card'),
  AppTransaction(id: 't13', amount: 75.00, category: 'Entertainment', type: TxType.expense, note: 'Cinema + dinner',       date: _d(8),  paymentMethod: 'Card'),
  AppTransaction(id: 't14', amount: 280,   category: 'Shopping',      type: TxType.expense, note: 'Clothes shopping',      date: _d(9),  paymentMethod: 'Card'),
  AppTransaction(id: 't15', amount: 22.00, category: 'Transport',     type: TxType.expense, note: 'Monthly bus pass',      date: _d(10), paymentMethod: 'Card'),
  AppTransaction(id: 't16', amount: 500,   category: 'Business',      type: TxType.income,  note: 'Consulting fee',        date: _d(12), paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't17', amount: 90,    category: 'Bills',         type: TxType.expense, note: 'Internet bill',         date: _d(14), paymentMethod: 'Bank Transfer'),
  AppTransaction(id: 't18', amount: 40,    category: 'Education',     type: TxType.expense, note: 'Online course',         date: _d(15), paymentMethod: 'Card'),
];

final _demoBudgets = <Budget>[
  Budget(id: 'b1', category: 'Food',          limit: 300,  month: _now.month, year: _now.year),
  Budget(id: 'b2', category: 'Transport',     limit: 100,  month: _now.month, year: _now.year),
  Budget(id: 'b3', category: 'Shopping',      limit: 400,  month: _now.month, year: _now.year),
  Budget(id: 'b4', category: 'Bills',         limit: 250,  month: _now.month, year: _now.year),
  Budget(id: 'b5', category: 'Entertainment', limit: 150,  month: _now.month, year: _now.year),
  Budget(id: 'b6', category: 'Health',        limit: 100,  month: _now.month, year: _now.year),
];

class FinanceProvider extends ChangeNotifier {
  final List<AppTransaction> _txs = List.from(_demoTransactions);
  final List<Budget> _budgets = List.from(_demoBudgets);
  String _search = '';
  TxType? _typeFilter;

  // ── Transactions ─────────────────────────────────────────────────────────

  List<AppTransaction> get allTransactions => List.from(_txs)..sort((a, b) => b.date.compareTo(a.date));

  List<AppTransaction> get filteredTransactions => allTransactions.where((t) {
    final matchSearch = _search.isEmpty || t.category.toLowerCase().contains(_search.toLowerCase()) || (t.note?.toLowerCase().contains(_search.toLowerCase()) ?? false);
    final matchType = _typeFilter == null || t.type == _typeFilter;
    return matchSearch && matchType;
  }).toList();

  void setSearch(String v) { _search = v; notifyListeners(); }
  void setTypeFilter(TxType? v) { _typeFilter = v; notifyListeners(); }
  String get search => _search;
  TxType? get typeFilter => _typeFilter;

  // ── This month only ───────────────────────────────────────────────────────

  List<AppTransaction> get monthTransactions => _txs.where((t) => t.date.month == _now.month && t.date.year == _now.year).toList();

  double get monthIncome  => monthTransactions.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
  double get monthExpense => monthTransactions.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
  double get monthBalance => monthIncome - monthExpense;

  double get totalBalance => _txs.fold(0.0, (s, t) => s + (t.isIncome ? t.amount : -t.amount));

  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final t in monthTransactions.where((t) => t.isExpense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  // ── Last 7 days bar chart data ────────────────────────────────────────────
  List<double> get last7DaysExpenses {
    return List.generate(7, (i) {
      final day = DateTime(_now.year, _now.month, _now.day - (6 - i));
      return _txs.where((t) => t.isExpense && t.date.year == day.year && t.date.month == day.month && t.date.day == day.day).fold(0.0, (s, t) => s + t.amount);
    });
  }

  // ── Budgets ───────────────────────────────────────────────────────────────

  List<Budget> get budgets => _budgets;

  double spentForBudget(Budget b) => monthTransactions.where((t) => t.isExpense && t.category == b.category).fold(0.0, (s, t) => s + t.amount);

  void addBudget(Budget b) { _budgets.add(b); notifyListeners(); }
  void updateBudget(Budget b) {
    final i = _budgets.indexWhere((x) => x.id == b.id);
    if (i != -1) { _budgets[i] = b; notifyListeners(); }
  }
  void deleteBudget(String id) { _budgets.removeWhere((b) => b.id == id); notifyListeners(); }

  // ── CRUD ──────────────────────────────────────────────────────────────────

  void addTransaction(AppTransaction t) { _txs.insert(0, t); notifyListeners(); }

  void updateTransaction(AppTransaction updated) {
    final i = _txs.indexWhere((t) => t.id == updated.id);
    if (i != -1) { _txs[i] = updated; notifyListeners(); }
  }

  void deleteTransaction(String id) { _txs.removeWhere((t) => t.id == id); notifyListeners(); }

  AppTransaction? findById(String id) {
    try { return _txs.firstWhere((t) => t.id == id); } catch (_) { return null; }
  }
}
