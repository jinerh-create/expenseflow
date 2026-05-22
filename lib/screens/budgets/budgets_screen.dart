import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction.dart';
import '../../models/budget.dart';

const _uuid = Uuid();

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fin = context.watch<FinanceProvider>();
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final budgets = fin.budgets;
    final totalBudget = budgets.fold(0.0, (s, b) => s + b.limit);
    final totalSpent  = budgets.fold(0.0, (s, b) => s + fin.spentForBudget(b));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [IconButton(icon: const Icon(Icons.add), onPressed: () => _showAddBudget(context, fin))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Summary
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1200), Color(0xFF2A1E00)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
            ),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Total Budget', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  Text(currency.format(totalBudget), style: const TextStyle(color: AppColors.gold, fontSize: 26, fontWeight: FontWeight.w900)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('Spent', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  Text(currency.format(totalSpent), style: TextStyle(color: totalSpent > totalBudget ? AppColors.expense : AppColors.textPrimary, fontSize: 26, fontWeight: FontWeight.w900)),
                ]),
              ]),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: totalBudget > 0 ? (totalSpent / totalBudget).clamp(0.0, 1.0) : 0,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(_progressColor(totalBudget > 0 ? totalSpent / totalBudget : 0)),
                  minHeight: 10,
                ),
              ),
              const SizedBox(height: 8),
              Text('${currency.format(totalBudget - totalSpent)} remaining', style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ]),
          ),
          const SizedBox(height: 20),

          ...budgets.map((b) {
            final spent = fin.spentForBudget(b);
            final pct = b.limit > 0 ? (spent / b.limit).clamp(0.0, 1.0) : 0.0;
            final cat = findCategory(b.category);
            final barColor = _progressColor(pct);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: pct >= 1.0 ? AppColors.expense.withOpacity(0.4) : AppColors.border),
              ),
              child: Column(children: [
                Row(children: [
                  Text(cat?.emoji ?? '📦', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(b.category, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textPrimary))),
                  if (pct >= 0.9) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.expense.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                    child: Text(pct >= 1.0 ? 'OVER' : 'NEAR LIMIT', style: const TextStyle(color: AppColors.expense, fontSize: 9, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _showEditBudget(context, fin, b),
                    child: const Icon(Icons.edit_outlined, color: AppColors.textDim, size: 16),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () => fin.deleteBudget(b.id),
                    child: const Icon(Icons.close, color: AppColors.textDim, size: 16),
                  ),
                ]),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.border, valueColor: AlwaysStoppedAnimation(barColor), minHeight: 8),
                ),
                const SizedBox(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(currency.format(spent), style: TextStyle(color: barColor, fontWeight: FontWeight.w700, fontSize: 13)),
                  Text('of ${currency.format(b.limit)}', style: const TextStyle(color: AppColors.textDim, fontSize: 12)),
                ]),
              ]),
            );
          }),

          const SizedBox(height: 80),
        ]),
      ),
    );
  }

  Color _progressColor(double pct) {
    if (pct >= 1.0) return AppColors.expense;
    if (pct >= 0.8) return AppColors.warning;
    return AppColors.income;
  }

  void _showAddBudget(BuildContext context, FinanceProvider fin) {
    String category = kExpenseCategories.first.name;
    final limitCtrl = TextEditingController();
    showModalBottomSheet(context: context, backgroundColor: AppColors.card, isScrollControlled: true, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) {
      return StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Add Budget', style: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: category,
            dropdownColor: AppColors.card,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(labelText: 'Category'),
            items: kExpenseCategories.map((c) => DropdownMenuItem(value: c.name, child: Text('${c.emoji}  ${c.name}'))).toList(),
            onChanged: (v) => setS(() => category = v ?? category),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: limitCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(labelText: 'Monthly Limit', prefixText: '\$ '),
          ),
          const SizedBox(height: 20),
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: () {
              final limit = double.tryParse(limitCtrl.text) ?? 0;
              if (limit > 0) fin.addBudget(Budget(id: _uuid.v4(), category: category, limit: limit, month: DateTime.now().month, year: DateTime.now().year));
              Navigator.pop(context);
            },
            child: const Text('Add Budget'),
          )),
        ]),
      ));
    });
  }

  void _showEditBudget(BuildContext context, FinanceProvider fin, Budget b) {
    final ctrl = TextEditingController(text: b.limit.toStringAsFixed(0));
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: AppColors.card,
      title: Text('${findCategory(b.category)?.emoji ?? ''} ${b.category}'),
      content: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: const InputDecoration(labelText: 'Monthly Limit', prefixText: '\$ '),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(onPressed: () { final v = double.tryParse(ctrl.text) ?? 0; if (v > 0) fin.updateBudget(b.copyWith(limit: v)); Navigator.pop(context); }, child: const Text('Save')),
      ],
    ));
  }
}
