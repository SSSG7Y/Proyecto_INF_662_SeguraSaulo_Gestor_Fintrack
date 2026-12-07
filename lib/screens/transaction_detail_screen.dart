import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../widgets/theme_toggle_button.dart';

class TransactionDetailScreen extends StatefulWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late TransactionModel _tx;

  @override
  void initState() {
    super.initState();
    _tx = widget.transaction;
  }

  Future<void> _editTransaction() async {
    final finance = context.read<FinanceProvider>();
    if (finance.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay categorías disponibles')),
      );
      return;
    }

    int selectedCategoryId =
        _tx.categoryId ?? finance.categories.first.id ?? 1;
    if (!finance.categories.any((c) => c.id == selectedCategoryId)) {
      selectedCategoryId = finance.categories.first.id ?? 1;
    }
    String selectedType =
        _tx.type.toLowerCase() == 'ingreso' ? 'ingreso' : 'egreso';
    final descController =
        TextEditingController(text: _tx.description ?? '');
    final amountController =
        TextEditingController(text: _tx.amount.toString());

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Editar transacción'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        border: OutlineInputBorder(),
                      ),
                      items: finance.categories
                          .where((c) => c.id != null)
                          .map(
                            (CategoryModel cat) => DropdownMenuItem<int>(
                              value: cat.id,
                              child: Text(cat.name),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedCategoryId = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'ingreso',
                          child: Text('Ingreso'),
                        ),
                        DropdownMenuItem(
                          value: 'egreso',
                          child: Text('Egreso'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => selectedType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha y hora registradas',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock_clock, size: 20),
                      ),
                      child: Text(
                        _tx.time != null && _tx.time!.isNotEmpty
                            ? '${_tx.date} • ${_tx.time}'
                            : _tx.date,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final parsedAmount = double.tryParse(
                      amountController.text.trim().replaceAll(',', '.'),
                    );
                    if (parsedAmount == null || parsedAmount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ingresa un monto válido')),
                      );
                      return;
                    }

                    final desc = descController.text.trim();
                    final newTx = TransactionModel(
                      id: _tx.id,
                      categoryId: selectedCategoryId,
                      categoryName: finance.categories
                          .firstWhere((c) => c.id == selectedCategoryId)
                          .name,
                      name: _tx.name,
                      description: desc.isEmpty ? null : desc,
                      type: _tx.type.toLowerCase() == 'ahorro'
                          ? 'ahorro'
                          : selectedType,
                      amount: parsedAmount,
                      date: _tx.date,
                      time: _tx.time,
                    );

                    final ok = await finance.editTransaction(_tx.id!, newTx);
                    if (ok && mounted) {
                      setState(() => _tx = newTx);
                    }
                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext, ok);
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted) return;
    if (updated == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transacción actualizada')),
      );
    } else if (finance.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(finance.errorMessage!)),
      );
    }
  }

  Future<void> _deleteTransaction() async {
    if (_tx.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: const Text('¿Seguro que deseas eliminar esta transacción?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final finance = context.read<FinanceProvider>();
    final ok = await finance.removeTransaction(_tx.id!);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else if (finance.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(finance.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeLower = _tx.type.toLowerCase();
    final isSavings = typeLower == 'ahorro';
    final isIncome = typeLower == 'ingreso';
    final color = isSavings
        ? Colors.blue
        : (isIncome ? Colors.green : Colors.red);

    final descriptionText =
        (_tx.description != null && _tx.description!.trim().isNotEmpty)
            ? _tx.description!.trim()
            : 'Sin descripción';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de transacción'),
        actions: [
          const ThemeToggleButton(),
          if (_tx.id != null) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _editTransaction,
              tooltip: 'Editar',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteTransaction,
              tooltip: 'Eliminar',
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isSavings
                          ? Icons.savings
                          : (isIncome ? Icons.arrow_downward : Icons.arrow_upward),
                      color: color,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '\$${_tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                _detailRow('Tipo', _tx.type.toUpperCase()),
                const SizedBox(height: 10),
                _detailRow('Descripción', descriptionText),
                const SizedBox(height: 10),
                if (!isSavings) ...[
                  _detailRow(
                    'Categoría',
                    _tx.categoryName ?? 'Categoría #${_tx.categoryId ?? '-'}',
                  ),
                  const SizedBox(height: 10),
                ],
                _detailRow('Fecha', _tx.date),
                const SizedBox(height: 10),
                _detailRow(
                  'Hora',
                  _tx.time != null && _tx.time!.isNotEmpty
                      ? _tx.time!
                      : 'Sin hora registrada',
                ),
                const SizedBox(height: 10),
                _detailRow('ID de registro', '#${_tx.id ?? '-'}'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}