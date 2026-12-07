import 'package:flutter/material.dart';

class SummaryCardWidget extends StatelessWidget {
  final double ingresos;
  final double egresos;
  final double balance;
  final double ahorro;
  final double metaAhorro;
  final String plazoAhorro; // 'Corto plazo' | 'Largo plazo'
  final VoidCallback? onEditGoal;

  const SummaryCardWidget({
    super.key,
    required this.ingresos,
    required this.egresos,
    required this.balance,
    required this.ahorro,
    this.metaAhorro = 1000.0,
    this.plazoAhorro = 'Corto plazo',
    this.onEditGoal,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio =
        metaAhorro > 0 ? (ahorro / metaAhorro).clamp(0.0, 1.0) : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _AmountCol(
                    label: 'Ingresos',
                    value: '\$${ingresos.toStringAsFixed(2)}',
                    color: Colors.green,
                  ),
                ),
                Expanded(
                  child: _AmountCol(
                    label: 'Egresos',
                    value: '\$${egresos.toStringAsFixed(2)}',
                    color: Colors.red,
                  ),
                ),
                Expanded(
                  child: _AmountCol(
                    label: 'Balance',
                    value: '\$${balance.toStringAsFixed(2)}',
                    color: Colors.amber,
                  ),
                ),
                Expanded(
                  child: _AmountCol(
                    label: 'Ahorro',
                    value: '\$${ahorro.toStringAsFixed(2)}',
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    'Meta ($plazoAhorro): \$${ahorro.toStringAsFixed(2)} / \$${metaAhorro.toStringAsFixed(2)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onEditGoal,
                  child: Text(
                    '${(ratio * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
                color: Colors.blue,
                backgroundColor: Colors.blue.withValues(alpha: 0.16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountCol extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _AmountCol({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}