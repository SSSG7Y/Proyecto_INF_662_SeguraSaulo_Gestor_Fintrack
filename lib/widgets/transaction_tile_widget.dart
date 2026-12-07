import 'package:flutter/material.dart';
import '../models/transaction_model.dart';

class TransactionTileWidget extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionTileWidget({
    super.key,
    required this.transaction,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final typeLower = transaction.type.toLowerCase();
    final isSavings = typeLower == 'ahorro';
    final isIncome = typeLower == 'ingreso';

    final Color color = isSavings
        ? Colors.blue
        : (isIncome ? Colors.green : Colors.red);

    final IconData icon = isSavings
        ? Icons.savings
        : (isIncome ? Icons.arrow_downward : Icons.arrow_upward);

    final String titleText = isSavings
        ? (transaction.name?.trim().isNotEmpty == true
            ? transaction.name!.trim()
            : 'Ahorro')
        : (transaction.categoryName?.trim().isNotEmpty == true
            ? transaction.categoryName!.trim()
            : 'Categoría #${transaction.categoryId ?? '-'}');

    final String dateTimeText =
        transaction.time != null && transaction.time!.isNotEmpty
            ? '${transaction.date} • ${transaction.time}'
            : transaction.date;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(
          titleText,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (transaction.description != null &&
                transaction.description!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  transaction.description!.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const SizedBox(height: 2),
            Text(
              '${transaction.type} • $dateTimeText',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$${transaction.amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 15,
              ),
            ),
            if (onEdit != null)
              IconButton(
                icon: const Icon(Icons.edit, size: 20),
                onPressed: onEdit,
                tooltip: 'Editar',
              ),
            if (onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete, size: 20),
                onPressed: onDelete,
                tooltip: 'Eliminar',
              ),
          ],
        ),
      ),
    );
  }
}