import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../widgets/summary_card_widget.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/transaction_tile_widget.dart';
import 'categories_screen.dart';
import 'login_screen.dart';
import 'search_screen.dart';
import 'stats_screen.dart';
import 'transaction_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  String _typeFilter = 'todos';
  double _metaAhorro = 1000.0;
  String _plazoAhorro = 'Corto plazo';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<FinanceProvider>().loadAllData();
      }
    });
  }

  DateTime _nowLocal() => DateTime.now().toLocal();

  String _formatDateNow(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _formatTimeNow(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  double _sumByType(List<TransactionModel> list, String type) {
    return list
        .where((tx) => tx.type.toLowerCase() == type.toLowerCase())
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Deseas cerrar tu sesión actual?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _openSearchScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchScreen(initialTypeFilter: _typeFilter),
      ),
    );
    if (mounted) {
      context.read<FinanceProvider>().loadAllData();
    }
  }

  Future<void> _editSavingsGoal() async {
    final controller = TextEditingController(
      text: _metaAhorro.toStringAsFixed(0),
    );
    String selectedTerm = _plazoAhorro;

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Meta de ahorro'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Monto meta',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedTerm,
                decoration: const InputDecoration(
                  labelText: 'Plazo de la meta',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Corto plazo',
                    child: Text('Corto plazo'),
                  ),
                  DropdownMenuItem(
                    value: 'Largo plazo',
                    child: Text('Largo plazo'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedTerm = val);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final parsed = double.tryParse(
                  controller.text.trim().replaceAll(',', '.'),
                );
                if (parsed == null || parsed <= 0) return;
                setState(() {
                  _metaAhorro = parsed;
                  _plazoAhorro = selectedTerm;
                });
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Meta actualizada: \$${_metaAhorro.toStringAsFixed(2)} ($_plazoAhorro)',
          ),
        ),
      );
    }
  }

  Future<void> _openSavingsDialog({TransactionModel? existing}) async {
    final finance = context.read<FinanceProvider>();
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );

    final isNew = existing == null;
    final now = _nowLocal();
    final displayDate = isNew ? _formatDateNow(now) : existing.date;
    final displayTime =
        isNew ? _formatTimeNow(now) : (existing.time ?? 'Sin hora');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isNew ? 'Nuevo ahorro' : 'Editar ahorro'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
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
                  labelText: 'Fecha y hora',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock_clock, size: 20),
                ),
                child: Text('$displayDate  •  $displayTime'),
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
              final desc = descController.text.trim();
              final parsedAmount = double.tryParse(
                amountController.text.trim().replaceAll(',', '.'),
              );
              if (parsedAmount == null || parsedAmount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Ingresa un monto válido')),
                );
                return;
              }

              final fallbackCatId = existing?.categoryId ??
                  (finance.categories.isNotEmpty
                      ? finance.categories.first.id
                      : 1);
              final currentNow = _nowLocal();
              final dateVal = isNew ? _formatDateNow(currentNow) : existing.date;
              final timeVal =
                  isNew ? _formatTimeNow(currentNow) : existing.time;

              final txModel = TransactionModel(
                id: existing?.id,
                categoryId: fallbackCatId,
                name: 'Ahorro',
                description: desc.isEmpty ? null : desc,
                type: 'ahorro',
                amount: parsedAmount,
                date: dateVal,
                time: timeVal,
              );

              final ok = isNew
                  ? await finance.addTransaction(txModel)
                  : await finance.editTransaction(existing.id!, txModel);

              if (ok) {
                await finance.loadAllData();
              }

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext, ok);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (saved == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ahorro guardado correctamente')),
      );
    } else if (finance.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(finance.errorMessage!)),
      );
    }
  }

  Future<void> _openTransactionDialog({TransactionModel? existing}) async {
    if (existing != null && existing.type.toLowerCase() == 'ahorro') {
      await _openSavingsDialog(existing: existing);
      return;
    }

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

    String selectedType =
        (existing?.type == 'ingreso') ? 'ingreso' : 'egreso';
    final descController =
        TextEditingController(text: existing?.description ?? '');
    final amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );

    final isNew = existing == null;
    final now = _nowLocal();
    final displayDate = isNew ? _formatDateNow(now) : existing.date;
    final displayTime =
        isNew ? _formatTimeNow(now) : (existing.time ?? 'Sin hora');

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isNew ? 'Nueva transacción' : 'Editar transacción',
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
                      decoration: InputDecoration(
                        labelText: isNew
                            ? 'Fecha y hora actuales (no editables)'
                            : 'Fecha y hora registradas',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.lock_clock, size: 20),
                      ),
                      child: Text('$displayDate  •  $displayTime'),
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

                    final catName = finance.categories
                        .firstWhere((c) => c.id == selectedCategoryId)
                        .name;
                    final desc = descController.text.trim();
                    final currentNow = _nowLocal();

                    final txModel = TransactionModel(
                      id: existing?.id,
                      categoryId: selectedCategoryId,
                      categoryName: catName,
                      description: desc.isEmpty ? null : desc,
                      type: selectedType,
                      amount: parsedAmount,
                      date: isNew ? _formatDateNow(currentNow) : existing.date,
                      time: isNew
                          ? _formatTimeNow(currentNow)
                          : existing.time,
                    );

                    final ok = isNew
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

  Future<void> _confirmDelete(TransactionModel tx) async {
    if (tx.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar transacción'),
        content: Text(
          '¿Deseas eliminar este ${tx.type} de \$${tx.amount.toStringAsFixed(2)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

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

  List<TransactionModel> _applyTypeFilter(List<TransactionModel> list) {
    if (_typeFilter == 'todos') return list;
    return list
        .where((tx) => tx.type.toLowerCase() == _typeFilter.toLowerCase())
        .toList();
  }

  Widget _buildOverviewTab(FinanceProvider finance) {
    final visibleTransactions = _applyTypeFilter(finance.transactions);
    final totalIngresos = _sumByType(finance.transactions, 'ingreso');
    final totalEgresos = _sumByType(finance.transactions, 'egreso');
    final totalAhorro = _sumByType(finance.transactions, 'ahorro');
    final totalBalance = totalIngresos - totalEgresos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag),
            onPressed: _editSavingsGoal,
            tooltip: 'Meta de ahorro',
          ),
          const ThemeToggleButton(),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.small(
            heroTag: 'btn_ahorro',
            onPressed: () => _openSavingsDialog(),
            tooltip: 'Nuevo ahorro',
            child: const Icon(Icons.savings),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'btn_tx',
            onPressed: () => _openTransactionDialog(),
            tooltip: 'Nueva transacción',
            child: const Icon(Icons.add),
          ),
        ],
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
                          ? Colors.amber.shade900.withValues(alpha: 0.25)
                          : Colors.red.shade900.withValues(alpha: 0.25),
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
                    ingresos: totalIngresos,
                    egresos: totalEgresos,
                    balance: totalBalance,
                    ahorro: totalAhorro,
                    metaAhorro: _metaAhorro,
                    plazoAhorro: _plazoAhorro,
                    onEditGoal: _editSavingsGoal,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    readOnly: true,
                    onTap: _openSearchScreen,
                    decoration: const InputDecoration(
                      labelText: 'Buscar por categoría, fecha o monto',
                      prefixIcon: Icon(Icons.search),
                      suffixIcon: Icon(Icons.tune),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 10,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    segments: const [
                      ButtonSegment(
                        value: 'todos',
                        label: Text('Todos', maxLines: 1, softWrap: false),
                      ),
                      ButtonSegment(
                        value: 'ingreso',
                        label: Text('Ingresos', maxLines: 1, softWrap: false),
                      ),
                      ButtonSegment(
                        value: 'egreso',
                        label: Text('Egresos', maxLines: 1, softWrap: false),
                      ),
                      ButtonSegment(
                        value: 'ahorro',
                        label: Text('Ahorro', maxLines: 1, softWrap: false),
                      ),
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
                  if (visibleTransactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text('No hay transacciones para mostrar.'),
                      ),
                    )
                  else
                    ...visibleTransactions.map(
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

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();

    final pages = [
      _buildOverviewTab(finance),
      StatsScreen(metaAhorro: _metaAhorro),
      const CategoriesScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _navIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (index) {
          setState(() => _navIndex = index);
          if (index == 0 || index == 1) {
            finance.loadAllData();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Resumen',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Estadísticas',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Categorías',
          ),
        ],
      ),
    );
  }
}