import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../theme/app_theme.dart';

class CategoryIcon extends StatelessWidget {
  final String category;
  final TxType type;
  final double size;

  const CategoryIcon({super.key, required this.category, required this.type, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final cat = findCategory(category);
    final emoji = cat?.emoji ?? (type == TxType.income ? '💵' : '📦');
    final color = type == TxType.income ? AppColors.income : AppColors.expense;
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(size * 0.28), border: Border.all(color: color.withOpacity(0.2))),
      child: Center(child: Text(emoji, style: TextStyle(fontSize: size * 0.45))),
    );
  }
}
