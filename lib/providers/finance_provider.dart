import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/api_service.dart';

class FinanceProvider extends ChangeNotifier {
  final ApiService _apiService;
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<CategoryModel> _categories = [];
  List<TransactionModel> _transactions = [];
  double _ingresos = 0.0;
  double _egresos = 0.0;
  double _balance = 0.0;

  bool _isLoading = false;
  bool _isOffline = false;
  String? _errorMessage;

  FinanceProvider(this._apiService);

  List<CategoryModel> get categories => _categories;
  List<TransactionModel> get transactions => _transactions;
  double get ingresos => _ingresos;
  double get egresos => _egresos;
  double get balance => _balance;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String? get errorMessage => _errorMessage;

  Future<void> loadAllData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _apiService.getCategories(),
        _apiService.getTransactions(),
        _apiService.getSummary(),
      ]);

      final remoteCategories = results[0] as List<CategoryModel>;
      final remoteTransactions = results[1] as List<TransactionModel>;
      final summary = results[2] as Map<String, double>;

      _categories = remoteCategories;
      _transactions = remoteTransactions;
      _ingresos = summary['ingresos'] ?? 0.0;
      _egresos = summary['egresos'] ?? 0.0;
      _balance = summary['balance'] ?? (_ingresos - _egresos);
      _isOffline = false;

      await _dbHelper.cacheCategories(_categories);
      await _dbHelper.cacheTransactions(_transactions);
    } catch (_) {
      _categories = await _dbHelper.getCachedCategories();
      _transactions = await _dbHelper.getCachedTransactions();
      _recalculateSummaryFromTransactions();
      _isOffline = true;
      _errorMessage = 'Sin conexión con el servidor — mostrando caché local';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCategory(CategoryModel category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _apiService.createCategory(category);
      _categories = [..._categories, created];
      await _dbHelper.cacheCategories(_categories);
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al crear categoría: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editCategory(int id, CategoryModel category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updated = await _apiService.updateCategory(id, category);
      _categories = _categories
          .map((c) => c.id == id
              ? CategoryModel(
                  id: id,
                  name: updated.name.isNotEmpty ? updated.name : category.name,
                  type: updated.type ?? category.type,
                )
              : c)
          .toList();
      await _dbHelper.cacheCategories(_categories);
      await loadAllData();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al actualizar categoría: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removeCategory(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteCategory(id);
      _categories = _categories.where((c) => c.id != id).toList();
      await _dbHelper.cacheCategories(_categories);
      await loadAllData();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al eliminar categoría: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTransaction(TransactionModel tx) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.createTransaction(tx);
      await loadAllData();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al registrar transacción: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> editTransaction(int id, TransactionModel tx) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.updateTransaction(id, tx);
      await loadAllData();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al actualizar transacción: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> removeTransaction(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.deleteTransaction(id);
      await loadAllData();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error al eliminar transacción: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _recalculateSummaryFromTransactions() {
    double inc = 0.0;
    double exp = 0.0;
    for (final tx in _transactions) {
      if (tx.type.toLowerCase() == 'ingreso') {
        inc += tx.amount;
      } else {
        exp += tx.amount;
      }
    }
    _ingresos = inc;
    _egresos = exp;
    _balance = inc - exp;
  }
}