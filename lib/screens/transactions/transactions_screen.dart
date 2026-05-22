import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction.dart';
import '../../widgets/category_icon.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final txs = fin.filteredTransactions;
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    // Group by date
    final grouped = <String, List<AppTransaction>>{};
    for (final t in txs) {
      final key = DateFormat('MMMM d, yyyy').format(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }
    final days = grouped.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen()))),
        ],
      ),
      body: Column(children: [
        // Search + filter
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            onChanged: fin.setSearch,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(hintText: 'Search transactions…', prefixIcon: Icon(Icons.search, color: AppColors.textDim, size: 20)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            _filterChip('All', null, fin),
            const SizedBox(width: 8),
            _filterChip('Income', TxType.income, fin),
            const SizedBox(width: 8),
            _filterChip('Expense', TxType.expense, fin),
          ]),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: txs.isEmpty
              ? const Center(child: Text('No transactions found', style: TextStyle(color: AppColors.textDim)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: days.length,
                  itemBuilder: (_, di) {
                    final day = days[di];
                    final dayTxs = grouped[day]!;
                    final dayTotal = dayTxs.fold(0.0, (s, t) => s + (t.isIncome ? t.amount : -t.amount));
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 12, bottom: 6),
                        child: Row(children: [
                          Text(day, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text(
                            '${dayTotal >= 0 ? '+' : ''}${currency.format(dayTotal)}',
                            style: TextStyle(color: dayTotal >= 0 ? AppColors.income : AppColors.expense, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ]),
                      ),
                      ...dayTxs.map((t) => _txTile(context, t, currency, fin)),
                    ]);
                  },
                ),
        ),
      ]),
    );
  }

  Widget _filterChip(String label, TxType? type, FinanceProvider fin) {
    final selected = fin.typeFilter == type;
    Color color = AppColors.primary;
    if (type == TxType.income) color = AppColors.income;
    if (type == TxType.expense) color = AppColors.expense;
    return GestureDetector(
      onTap: () => fin.setTypeFilter(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.15) : AppColors.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppColors.border),
        ),
        child: Text(label, style: TextStyle(color: selected ? color : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _txTile(BuildContext context, AppTransaction t, NumberFormat currency, FinanceProvider fin) {
    final color = t.isIncome ? AppColors.income : AppColors.expense;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddTransactionScreen(transaction: t))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          CategoryIcon(category: t.category, type: t.type, size: 44),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.category, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
            Text(t.note ?? t.paymentMethod, style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('${t.isIncome ? '+' : '-'}${currency.format(t.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 2),
            GestureDetector(
              onTap: () => _confirmDelete(context, fin, t.id),
              child: const Icon(Icons.close, size: 14, color: AppColors.textDim),
            ),
          ]),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context, FinanceProvider fin, String id) {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: AppColors.card,
      title: const Text('Delete transaction?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () { fin.deleteTransaction(id); Navigator.pop(context); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.expense), child: const Text('Delete')),
      ],
    ));
  }
}
