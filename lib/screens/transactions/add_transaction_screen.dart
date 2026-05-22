import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../providers/finance_provider.dart';
import '../../models/transaction.dart';

const _uuid = Uuid();
const _paymentMethods = ['Cash', 'Card', 'Bank Transfer', 'Mobile Pay', 'Cheque'];

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? transaction;
  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TxType _type = widget.transaction?.type ?? TxType.expense;
  late String _category;
  late TextEditingController _amount;
  late TextEditingController _note;
  late DateTime _date;
  late String _paymentMethod;
  final _form = GlobalKey<FormState>();

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _type   = t?.type ?? TxType.expense;
    _category = t?.category ?? (_type == TxType.expense ? 'Food' : 'Salary');
    _amount = TextEditingController(text: t != null ? t.amount.toStringAsFixed(2) : '');
    _note   = TextEditingController(text: t?.note ?? '');
    _date   = t?.date ?? DateTime.now();
    _paymentMethod = t?.paymentMethod ?? 'Cash';
  }

  @override
  void dispose() { _amount.dispose(); _note.dispose(); super.dispose(); }

  List<Category> get _cats => _type == TxType.expense ? kExpenseCategories : kIncomeCategories;

  void _save() {
    if (!_form.currentState!.validate()) return;
    final fin = context.read<FinanceProvider>();
    final tx = AppTransaction(
      id: widget.transaction?.id ?? _uuid.v4(),
      amount: double.tryParse(_amount.text) ?? 0,
      category: _category,
      type: _type,
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      date: _date,
      paymentMethod: _paymentMethod,
    );
    if (_isEditing) fin.updateTransaction(tx); else fin.addTransaction(tx);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final incomeColor = AppColors.income;
    final expenseColor = AppColors.expense;
    final activeColor = _type == TxType.income ? incomeColor : expenseColor;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Type toggle
            Container(
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
              child: Row(children: [
                Expanded(child: GestureDetector(
                  onTap: () => setState(() { _type = TxType.expense; _category = 'Food'; }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _type == TxType.expense ? expenseColor.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      border: _type == TxType.expense ? Border.all(color: expenseColor.withOpacity(0.5)) : null,
                    ),
                    child: Center(child: Text('Expense', style: TextStyle(color: _type == TxType.expense ? expenseColor : AppColors.textDim, fontWeight: FontWeight.w700))),
                  ),
                )),
                Expanded(child: GestureDetector(
                  onTap: () => setState(() { _type = TxType.income; _category = 'Salary'; }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: _type == TxType.income ? incomeColor.withOpacity(0.15) : Colors.transparent,
                      borderRadius: BorderRadius.circular(11),
                      border: _type == TxType.income ? Border.all(color: incomeColor.withOpacity(0.5)) : null,
                    ),
                    child: Center(child: Text('Income', style: TextStyle(color: _type == TxType.income ? incomeColor : AppColors.textDim, fontWeight: FontWeight.w700))),
                  ),
                )),
              ]),
            ),
            const SizedBox(height: 20),

            // Amount
            TextFormField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))],
              style: TextStyle(color: activeColor, fontSize: 28, fontWeight: FontWeight.w900),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: TextStyle(color: activeColor.withOpacity(0.3), fontSize: 28, fontWeight: FontWeight.w900),
                prefixText: '\$ ',
                prefixStyle: TextStyle(color: activeColor, fontSize: 22, fontWeight: FontWeight.w800),
                filled: true, fillColor: activeColor.withOpacity(0.06),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: activeColor.withOpacity(0.3))),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: activeColor.withOpacity(0.2))),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: activeColor, width: 1.5)),
              ),
              validator: (v) => (v == null || v.isEmpty || double.tryParse(v) == null) ? 'Enter a valid amount' : null,
            ),
            const SizedBox(height: 20),

            // Category grid
            const Text('Category', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: _cats.map((cat) {
              final selected = cat.name == _category;
              return GestureDetector(
                onTap: () => setState(() => _category = cat.name),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? activeColor.withOpacity(0.15) : AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: selected ? activeColor.withOpacity(0.6) : AppColors.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(cat.emoji, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 5),
                    Text(cat.name, style: TextStyle(color: selected ? activeColor : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                  ]),
                ),
              );
            }).toList()),
            const SizedBox(height: 20),

            // Date
            const Text('Date', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(2020), lastDate: DateTime.now());
                if (picked != null) setState(() => _date = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
                child: Row(children: [
                  const Icon(Icons.calendar_today_outlined, color: AppColors.textSecondary, size: 18),
                  const SizedBox(width: 10),
                  Text(DateFormat('MMMM d, yyyy').format(_date), style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            // Payment method
            const Text('Payment Method', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              dropdownColor: AppColors.card,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(prefixIcon: Icon(Icons.credit_card_outlined, color: AppColors.textSecondary, size: 20)),
              items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (v) => setState(() => _paymentMethod = v ?? _paymentMethod),
            ),
            const SizedBox(height: 16),

            // Note
            TextFormField(
              controller: _note,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.notes_outlined, color: AppColors.textSecondary, size: 20),
              ),
            ),
            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(backgroundColor: activeColor, foregroundColor: Colors.black),
                child: Text(_isEditing ? 'Save Changes' : 'Add Transaction'),
              ),
            ),
            const SizedBox(height: 80),
          ]),
        ),
      ),
    );
  }
}
