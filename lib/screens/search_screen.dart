import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/transaction_tile_widget.dart';
import 'transaction_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final String initialTypeFilter;

  const SearchScreen({
    super.key,
    this.initialTypeFilter = 'todos',
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _typeFilter;
  String _periodFilter = 'todo';
  int? _categoryFilter;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _typeFilter = widget.initialTypeFilter;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matchesPeriod(TransactionModel tx) {
    if (_periodFilter == 'todo') return true;
    final parsed = DateTime.tryParse(tx.date);
    if (parsed == null) return true;

    final now = DateTime.now();
    final txDateOnly = DateTime(parsed.year, parsed.month, parsed.day);
    final todayOnly = DateTime(now.year, now.month, now.day);
    final diffDays = todayOnly.difference(txDateOnly).inDays;

    switch (_periodFilter) {
      case '24h':
        return diffDays <= 1;
      case '7d':
        return diffDays <= 7;
      case '30d':
        return diffDays <= 30;
      default:
        return true;
    }
  }

  List<TransactionModel> _filtered(List<TransactionModel> list) {
    return list.where((tx) {
      final matchesType = _typeFilter == 'todos' ||
          tx.type.toLowerCase() == _typeFilter.toLowerCase();
      final matchesCategory =
          _categoryFilter == null || tx.categoryId == _categoryFilter;
      final matchesPeriod = _matchesPeriod(tx);

      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return matchesType && matchesCategory && matchesPeriod;

      final catLabel =
          (tx.categoryName ?? 'categoría #${tx.categoryId}').toLowerCase();
      final matchesQuery = catLabel.contains(q) ||
          tx.date.toLowerCase().contains(q) ||
          tx.amount.toString().contains(q);

      return matchesType && matchesCategory && matchesPeriod && matchesQuery;
    }).toList();
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _typeFilter = 'todos';
      _periodFilter = 'todo';
      _categoryFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final results = _filtered(finance.transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar y filtrar'),
        actions: [
          TextButton(
            onPressed: _clearFilters,
            child: const Text('Limpiar'),
          ),
          const ThemeToggleButton(),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _searchController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Buscar por categoría, fecha o monto',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
            onChanged: (val) => setState(() => _query = val),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'todos', label: Text('Todos')),
              ButtonSegment(value: 'ingreso', label: Text('Ingresos')),
              ButtonSegment(value: 'egreso', label: Text('Egresos')),
              ButtonSegment(value: 'ahorro', label: Text('Ahorro')),
            ],
            selected: {_typeFilter},
            onSelectionChanged: (selection) {
              setState(() => _typeFilter = selection.first);
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Período',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final p in const [
                  ('todo', 'Todo'),
                  ('24h', '24h'),
                  ('7d', '7 días'),
                  ('30d', '30 días'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(p.$2),
                      selected: _periodFilter == p.$1,
                      onSelected: (_) => setState(() => _periodFilter = p.$1),
                    ),
                  ),
              ],
            ),
          ),
          if (finance.categories.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Categoría',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('Todas'),
                      selected: _categoryFilter == null,
                      onSelected: (_) => setState(() => _categoryFilter = null),
                    ),
                  ),
                  ...finance.categories.where((c) => c.id != null).map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat.name),
                            selected: _categoryFilter == cat.id,
                            onSelected: (_) => setState(
                              () => _categoryFilter =
                                  _categoryFilter == cat.id ? null : cat.id,
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Resultados (${results.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text('No hay coincidencias con los filtros actuales.'),
              ),
            )
          else
            ...results.map(
              (tx) => TransactionTileWidget(
                transaction: tx,
                onTap: () async {
                  await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => TransactionDetailScreen(transaction: tx),
                    ),
                  );
                  if (context.mounted) {
                    context.read<FinanceProvider>().loadAllData();
                  }
                },
                onEdit: () async {
                  await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => TransactionDetailScreen(transaction: tx),
                    ),
                  );
                  if (context.mounted) {
                    context.read<FinanceProvider>().loadAllData();
                  }
                },
                onDelete: () async {
                  if (tx.id == null) return;
                  await context.read<FinanceProvider>().removeTransaction(tx.id!);
                },
              ),
            ),
        ],
      ),
    );
  }
}