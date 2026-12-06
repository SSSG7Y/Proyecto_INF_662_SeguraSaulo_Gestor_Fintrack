import 'package:flutter/material.dart';

class SummaryCardWidget extends StatelessWidget {
  final double ingresos;
  final double egresos;
  final double balance;

  const SummaryCardWidget({
    super.key,
    required this.ingresos,
    required this.egresos,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _SummaryItem(
              label: 'Ingresos',
              value: ingresos,
              color: Colors.green,
            ),
            _SummaryItem(
              label: 'Egresos',
              value: egresos,
              color: Colors.red,
            ),
            _SummaryItem(
              label: 'Balance',
              value: balance,
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}