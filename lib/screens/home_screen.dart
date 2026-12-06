import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/auth_provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/summary_card_widget.dart';
import '../widgets/transaction_tile_widget.dart';
import 'categories_screen.dart';
import 'login_screen.dart';
import 'transaction_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _typeFilter = 'todos';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FinanceProvider>().loadAllData();
    });
  }

  Future<void> _openTransactionDialog({TransactionModel? existing}) async {
    final finance = context.read<FinanceProvider>();
    if (finance.categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No hay categorías disponibles para registrar.'),
        ),
      );
      return;
    }

    int selectedCategoryId =
        existing?.categoryId ?? finance.categories.first.id ?? 1;
    if (!finance.categories.any((c) => c.id == selectedCategoryId)) {
      selectedCategoryId = finance.categories.first.id ?? 1;
    }

    String selectedType = existing?.type ?? 'egreso';
    final amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );
    final dateController = TextEditingController(
      text: existing?.date ?? DateTime.now().toIso8601String().split('T').first,
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Nueva transacción' : 'Editar transacción',
              ),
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

                    final txModel = TransactionModel(
                      id: existing?.id,
                      categoryId: selectedCategoryId,
                      type: selectedType,
                      amount: parsedAmount,
                      date: dateController.text.trim(),
                    );

                    final ok = existing == null
                        ? await finance.addTransaction(txModel)
                        : await finance.editTransaction(existing.id!, txModel);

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

    amountController.dispose();
    dateController.dispose();

    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transacción guardada correctamente')),
      );
    } else if (finance.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(finance.errorMessage!)),
      );
    }
  }

  Future<void> _openDetail(TransactionModel tx) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TransactionDetailScreen(transaction: tx),
      ),
    );
    if (mounted) {
      context.read<FinanceProvider>().loadAllData();
    }
  }

  Future<void> _openCategories() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CategoriesScreen()),
    );
    if (mounted) {
      context.read<FinanceProvider>().loadAllData();
    }
  }

  Future<void> _confirmDelete(TransactionModel tx) async {
    if (tx.id == null) return;
    final finance = context.read<FinanceProvider>();
    final ok = await finance.removeTransaction(tx.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Transacción eliminada'
              : (finance.errorMessage ?? 'No se pudo eliminar'),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  List<TransactionModel> _applyFilters(List<TransactionModel> list) {
    return list.where((tx) {
      final matchesType = _typeFilter == 'todos' ||
          tx.type.toLowerCase() == _typeFilter.toLowerCase();
      final q = _searchQuery.trim().toLowerCase();
      if (q.isEmpty) return matchesType;

      final catLabel =
          (tx.categoryName ?? 'categoría #${tx.categoryId}').toLowerCase();
      final matchesQuery = catLabel.contains(q) ||
          tx.date.toLowerCase().contains(q) ||
          tx.amount.toString().contains(q);
      return matchesType && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final filteredTransactions = _applyFilters(finance.transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FinTrack — Resumen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.category),
            onPressed: _openCategories,
            tooltip: 'Categorías',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => finance.loadAllData(),
            tooltip: 'Actualizar',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTransactionDialog(),
        child: const Icon(Icons.add),
      ),
      body: finance.isLoading && finance.transactions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => finance.loadAllData(),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (finance.errorMessage != null)
                    Card(
                      color: finance.isOffline
                          ? Colors.amber.shade100
                          : Colors.red.shade100,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(child: Text(finance.errorMessage!)),
                            TextButton.icon(
                              onPressed: () => finance.loadAllData(),
                              icon: const Icon(Icons.replay, size: 18),
                              label: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SummaryCardWidget(
                    ingresos: finance.ingresos,
                    egresos: finance.egresos,
                    balance: finance.balance,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Buscar por categoría, fecha o monto',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'todos', label: Text('Todos')),
                      ButtonSegment(value: 'ingreso', label: Text('Ingresos')),
                      ButtonSegment(value: 'egreso', label: Text('Egresos')),
                    ],
                    selected: {_typeFilter},
                    onSelectionChanged: (selection) {
                      setState(() => _typeFilter = selection.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Transacciones',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (filteredTransactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('No hay transacciones para mostrar.'),
                      ),
                    )
                  else
                    ...filteredTransactions.map(
                      (tx) => TransactionTileWidget(
                        transaction: tx,
                        onTap: () => _openDetail(tx),
                        onEdit: () => _openTransactionDialog(existing: tx),
                        onDelete: () => _confirmDelete(tx),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}