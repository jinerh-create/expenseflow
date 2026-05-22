import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  static const _categoryColors = [
    AppColors.primary, AppColors.gold, AppColors.purple, AppColors.blue,
    AppColors.warning, AppColors.expense, AppColors.income,
    Color(0xFFFF9FF3), Color(0xFF00D2D3), Color(0xFFFF9F43),
  ];

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final catSpend = fin.expenseByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final totalExpense = fin.monthExpense;

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Summary row
          Row(children: [
            Expanded(child: _summaryCard('Income', currency.format(fin.monthIncome), AppColors.income, Icons.arrow_downward)),
            const SizedBox(width: 12),
            Expanded(child: _summaryCard('Expense', currency.format(fin.monthExpense), AppColors.expense, Icons.arrow_upward)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _summaryCard('Saved', currency.format(fin.monthBalance), fin.monthBalance >= 0 ? AppColors.primary : AppColors.expense, Icons.savings_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _summaryCard('Transactions', '${fin.monthTransactions.length}', AppColors.gold, Icons.receipt_long_outlined)),
          ]),
          const SizedBox(height: 24),

          // Pie chart
          if (catSpend.isNotEmpty) ...[
            const Text('Expense Breakdown', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(children: [
                SizedBox(
                  height: 200,
                  child: PieChart(PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                    sections: catSpend.asMap().entries.map((e) {
                      final pct = totalExpense > 0 ? e.value.value / totalExpense : 0.0;
                      final color = _categoryColors[e.key % _categoryColors.length];
                      return PieChartSectionData(
                        value: e.value.value,
                        color: color,
                        radius: 40,
                        title: '${(pct * 100).toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      );
                    }).toList(),
                  )),
                ),
                const SizedBox(height: 16),
                Wrap(spacing: 12, runSpacing: 8, children: catSpend.asMap().entries.map((e) {
                  final color = _categoryColors[e.key % _categoryColors.length];
                  final cat = findCategory(e.value.key);
                  return Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text('${cat?.emoji ?? ''} ${e.value.key}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                  ]);
                }).toList()),
              ]),
            ),
            const SizedBox(height: 20),

            // Category detail list
            const Text('By Category', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(children: catSpend.asMap().entries.map((e) {
                final pct = totalExpense > 0 ? e.value.value / totalExpense : 0.0;
                final cat = findCategory(e.value.key);
                final color = _categoryColors[e.key % _categoryColors.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(children: [
                    Row(children: [
                      Text(cat?.emoji ?? '📦', style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.value.key, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13))),
                      Text(currency.format(e.value.value), style: TextStyle(color: color, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Text('${(pct * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.border, valueColor: AlwaysStoppedAnimation(color), minHeight: 5)),
                  ]),
                );
              }).toList()),
            ),
          ],
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _summaryCard(String label, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 18)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.textDim, fontSize: 10, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w800)),
        ])),
      ]),
    );
  }
}
