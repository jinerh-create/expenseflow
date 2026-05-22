import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction.dart';
import '../../widgets/category_icon.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final expenses7 = fin.last7DaysExpenses;
    final maxBar = expenses7.fold(0.0, (m, v) => v > m ? v : m).clamp(1.0, double.infinity);
    final catSpend = fin.expenseByCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('ExpenseFlow'),
        actions: [IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {})],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

          // ── Balance card ───────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF003D2E), Color(0xFF005740), Color(0xFF00785A)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 8))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Total Balance', style: TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 6),
              Text(
                currency.format(fin.totalBalance),
                style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -0.5),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(child: _balanceChip('↓ Income', currency.format(fin.monthIncome), AppColors.income)),
                const SizedBox(width: 12),
                Expanded(child: _balanceChip('↑ Expenses', currency.format(fin.monthExpense), AppColors.expense)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Savings summary ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Text('💰', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Monthly Savings', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                Text(
                  currency.format(fin.monthBalance),
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: fin.monthBalance >= 0 ? AppColors.income : AppColors.expense),
                ),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: fin.monthBalance >= 0 ? AppColors.income.withOpacity(0.1) : AppColors.expense.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  fin.monthIncome > 0 ? '${((fin.monthBalance / fin.monthIncome) * 100).toStringAsFixed(0)}% saved' : '—',
                  style: TextStyle(color: fin.monthBalance >= 0 ? AppColors.income : AppColors.expense, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Spending last 7 days ──────────────────────────────────────
          _sectionTitle('Last 7 Days', Icons.bar_chart_outlined, AppColors.primary),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: SizedBox(
              height: 140,
              child: BarChart(BarChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => const FlLine(color: AppColors.border, strokeWidth: 0.5)),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (v, _) {
                      final day = DateTime.now().subtract(Duration(days: 6 - v.toInt()));
                      return Padding(padding: const EdgeInsets.only(top: 4), child: Text(DateFormat('E').format(day), style: const TextStyle(color: AppColors.textDim, fontSize: 10)));
                    },
                  )),
                ),
                barGroups: expenses7.asMap().entries.map((e) => BarChartGroupData(
                  x: e.key,
                  barRods: [BarChartRodData(
                    toY: e.value,
                    color: e.key == 6 ? AppColors.primary : AppColors.expense.withOpacity(0.6),
                    width: 22, borderRadius: BorderRadius.circular(4),
                    backDrawRodData: BackgroundBarChartRodData(show: true, toY: maxBar, color: AppColors.border.withOpacity(0.3)),
                  )],
                )).toList(),
              )),
            ),
          ),
          const SizedBox(height: 20),

          // ── Spending by category ──────────────────────────────────────
          if (catSpend.isNotEmpty) ...[
            _sectionTitle('This Month', Icons.pie_chart_outline, AppColors.gold),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
              child: Column(children: catSpend.take(5).map((e) {
                final pct = fin.monthExpense > 0 ? e.value / fin.monthExpense : 0.0;
                final cat = findCategory(e.key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(children: [
                    Row(children: [
                      Text(cat?.emoji ?? '📦', style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(e.key, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13))),
                      Text(NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(e.value), style: const TextStyle(color: AppColors.expense, fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(width: 8),
                      Text('${(pct * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.border, valueColor: const AlwaysStoppedAnimation(AppColors.expense), minHeight: 5),
                    ),
                  ]),
                );
              }).toList()),
            ),
            const SizedBox(height: 20),
          ],

          // ── Recent transactions ────────────────────────────────────────
          _sectionTitle('Recent', Icons.receipt_long_outlined, AppColors.textSecondary),
          const SizedBox(height: 10),
          ...fin.allTransactions.take(5).map((t) => _txTile(t, currency)),
          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Widget _balanceChip(String label, String amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(color: color.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(amount, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _sectionTitle(String text, IconData icon, Color color) {
    return Row(children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 8),
      Text(text, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
    ]);
  }

  Widget _txTile(AppTransaction t, NumberFormat currency) {
    final color = t.isIncome ? AppColors.income : AppColors.expense;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        CategoryIcon(category: t.category, type: t.type, size: 42),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.category, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.textPrimary)),
          Text(t.note ?? t.paymentMethod, style: const TextStyle(color: AppColors.textDim, fontSize: 11)),
        ])),
        Text('${t.isIncome ? '+' : '-'}${currency.format(t.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 14)),
      ]),
    );
  }
}
