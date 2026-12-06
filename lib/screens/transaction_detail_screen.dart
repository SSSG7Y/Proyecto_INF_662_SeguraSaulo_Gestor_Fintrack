import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';

class TransactionDetailScreen extends StatefulWidget {
  final TransactionModel transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  State<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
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
        const SnackBar(content: Text('No hay categorías disponibles.')),
      );
      return;
    }

    int selectedCategoryId = _tx.categoryId;
    if (!finance.categories.any((c) => c.id == selectedCategoryId)) {
      selectedCategoryId = finance.categories.first.id ?? 1;
    }

    String selectedType = _tx.type;
    final amountController = TextEditingController(text: _tx.amount.toString());
    final dateController = TextEditingController(text: _tx.date);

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
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'ingreso', child: Text('Ingreso')),
                        DropdownMenuItem(value: 'egreso', child: Text('Egreso')),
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
                    TextField(
                      controller: dateController,
                      decoration: const InputDecoration(
                        labelText: 'Fecha (YYYY-MM-DD)',
                        border: OutlineInputBorder(),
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

                    final editedModel = TransactionModel(
                      id: _tx.id,
                      categoryId: selectedCategoryId,
                      type: selectedType,
                      amount: parsedAmount,
                      date: dateController.text.trim(),
                    );

                    final ok = _tx.id != null
                        ? await finance.editTransaction(_tx.id!, editedModel)
                        : false;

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

    final finalAmount = double.tryParse(amountController.text.trim()) ?? _tx.amount;
    final finalDate = dateController.text.trim();
    amountController.dispose();
    dateController.dispose();

    if (!mounted) return;
    if (updated == true) {
      final refreshed = finance.transactions
          .where((item) => item.id == _tx.id)
          .cast<TransactionModel?>()
          .firstOrNull;
      setState(() {
        _tx = refreshed ??
            TransactionModel(
              id: _tx.id,
              categoryId: selectedCategoryId,
              categoryName: finance.categories
                  .where((c) => c.id == selectedCategoryId)
                  .map((c) => c.name)
                  .firstOrNull,
              type: selectedType,
              amount: finalAmount,
              date: finalDate,
            );
      });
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
    final finance = context.read<FinanceProvider>();
    final ok = await finance.removeTransaction(_tx.id!);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(finance.errorMessage ?? 'No se pudo eliminar'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _tx.type.toLowerCase() == 'ingreso';
    final categoryLabel = _tx.categoryName ?? 'Categoría #${_tx.categoryId}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de transacción'),
        actions: [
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isIncome ? Colors.green : Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '\$${_tx.amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: isIncome ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                _DetailRow(label: 'Tipo', value: _tx.type.toUpperCase()),
                _DetailRow(label: 'Categoría', value: categoryLabel),
                _DetailRow(label: 'Fecha', value: _tx.date),
                _DetailRow(
                  label: 'ID de registro',
                  value: _tx.id != null ? '#${_tx.id}' : 'Sin ID',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(value),
        ],
      ),
    );
  }
}