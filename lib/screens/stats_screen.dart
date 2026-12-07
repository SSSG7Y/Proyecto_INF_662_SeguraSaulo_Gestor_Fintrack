import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../widgets/theme_toggle_button.dart';

class StatsScreen extends StatelessWidget {
  final double metaAhorro;

  const StatsScreen({
    super.key,
    this.metaAhorro = 1000.0,
  });

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final transactions = finance.transactions;

    double ahorrado = 0.0;
    double ganado = 0.0;
    double gastado = 0.0;

    final Map<String, double> incomeByCategory = {};
    final Map<String, double> expenseByCategory = {};
    final Map<String, int> countByCategory = {};
    final List<TransactionModel> savingsList = [];

    for (final TransactionModel tx in transactions) {
      final type = tx.type.toLowerCase();
      if (type == 'ahorro') {
        ahorrado += tx.amount;
        savingsList.add(tx);
        continue;
      }

      final label = tx.categoryName ?? 'Categoría #${tx.categoryId}';
      countByCategory[label] = (countByCategory[label] ?? 0) + 1;

      if (type == 'ingreso') {
        ganado += tx.amount;
        incomeByCategory[label] = (incomeByCategory[label] ?? 0) + tx.amount;
      } else {
        gastado += tx.amount;
        expenseByCategory[label] = (expenseByCategory[label] ?? 0) + tx.amount;
      }
    }

    final sortedIncomes = incomeByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final sortedExpenses = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final double ahorroPct = ganado > 0 ? ((ahorrado / ganado) * 100) : 0.0;
    final double gastoPct = ganado > 0 ? ((gastado / ganado) * 100) : 0.0;
    final double goalRatio =
        metaAhorro > 0 ? (ahorrado / metaAhorro).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas'),
        actions: const [ThemeToggleButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () => finance.loadAllData(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Ahorro, Ingreso y Egreso',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatMetric(
                            label: 'Ahorro',
                            value: '\$${ahorrado.toStringAsFixed(2)}',
                            color: Colors.blue,
                          ),
                        ),
                        Expanded(
                          child: _StatMetric(
                            label: 'Ingreso',
                            value: '\$${ganado.toStringAsFixed(2)}',
                            color: Colors.green,
                          ),
                        ),
                        Expanded(
                          child: _StatMetric(
                            label: 'Egreso',
                            value: '\$${gastado.toStringAsFixed(2)}',
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'De lo ganado: ${ahorroPct.toStringAsFixed(1)}% ahorrado  •  ${gastoPct.toStringAsFixed(1)}% gastado',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            'Progreso de ahorro: \$${ahorrado.toStringAsFixed(2)} / \$${metaAhorro.toStringAsFixed(2)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(goalRatio * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: goalRatio,
                        minHeight: 10,
                        color: Colors.blue,
                        backgroundColor: Colors.blue.withValues(alpha: 0.16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ahorros registrados',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (savingsList.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hay ahorros registrados aún.'),
                ),
              )
            else
              ...savingsList.map(
                (tx) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.savings, color: Colors.blue),
                    title: Text(
                      '\$${tx.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    subtitle: Text(
                      [
                        if (tx.description != null &&
                            tx.description!.trim().isNotEmpty)
                          tx.description!.trim(),
                        tx.time != null && tx.time!.isNotEmpty
                            ? '${tx.date} • ${tx.time}'
                            : tx.date,
                      ].join(' • '),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Text(
              'Ingresos por categoría',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (sortedIncomes.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hay ingresos registrados aún.'),
                ),
              )
            else
              ...sortedIncomes.map((entry) {
                final pct = ganado > 0 ? (entry.value / ganado) : 0.0;
                return _CategoryBreakdownTile(
                  category: entry.key,
                  amount: entry.value,
                  percentage: pct,
                  count: countByCategory[entry.key] ?? 0,
                  color: Colors.green,
                );
              }),
            const SizedBox(height: 16),
            const Text(
              'Egresos por categoría',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (sortedExpenses.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No hay egresos registrados aún.'),
                ),
              )
            else
              ...sortedExpenses.map((entry) {
                final pct = gastado > 0 ? (entry.value / gastado) : 0.0;
                return _CategoryBreakdownTile(
                  category: entry.key,
                  amount: entry.value,
                  percentage: pct,
                  count: countByCategory[entry.key] ?? 0,
                  color: Colors.redAccent,
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _StatMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatMetric({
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
            fontSize: 12,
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
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CategoryBreakdownTile extends StatelessWidget {
  final String category;
  final double amount;
  final double percentage;
  final int count;
  final Color color;

  const _CategoryBreakdownTile({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '$category ($count)',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '\$${amount.toStringAsFixed(2)}  •  ${(percentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: percentage.clamp(0.0, 1.0),
                minHeight: 8,
                color: color,
                backgroundColor: color.withValues(alpha: 0.16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}