import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException ($statusCode): $message';
}

class ApiService {
  static const Duration _requestTimeout = Duration(seconds: 10);
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;

  Map<String, String> _headers({bool requiresAuth = true}) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (requiresAuth && _token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  dynamic _decodeBody(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return response.body;
    }
  }

  void _checkStatus(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    final decoded = _decodeBody(response);
    String message = 'Error en la petición';
    if (decoded is Map<String, dynamic>) {
      message = decoded['message']?.toString() ?? message;
    }
    throw ApiException(response.statusCode, message);
  }

  Future<String> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.loginEndpoint),
          headers: _headers(requiresAuth: false),
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response) as Map<String, dynamic>;
    final token = decoded['access_token']?.toString() ??
        decoded['token']?.toString() ??
        '';
    if (token.isEmpty) {
      throw ApiException(500, 'No se recibió access_token en la respuesta');
    }
    _token = token;
    return token;
  }

  Future<void> logout() async {
    if (_token == null) return;
    final response = await http
        .post(
          Uri.parse(ApiConfig.logoutEndpoint),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);
    _token = null;
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.categoriesEndpoint),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response);
    final list = decoded is Map<String, dynamic> && decoded['data'] is List
        ? decoded['data'] as List
        : (decoded is List ? decoded : []);

    return list
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> createCategory(CategoryModel category) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.categoriesEndpoint),
          headers: _headers(),
          body: jsonEncode(category.toJson()),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response);
    if (decoded is Map<String, dynamic>) {
      final map = decoded['data'] is Map<String, dynamic>
          ? decoded['data'] as Map<String, dynamic>
          : decoded;
      return CategoryModel.fromJson(map);
    }
    return category;
  }

  Future<CategoryModel> updateCategory(int id, CategoryModel category) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.categoriesEndpoint}/$id'),
          headers: _headers(),
          body: jsonEncode(category.toJson()),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response);
    if (decoded is Map<String, dynamic>) {
      final map = decoded['data'] is Map<String, dynamic>
          ? decoded['data'] as Map<String, dynamic>
          : decoded;
      return CategoryModel.fromJson(map);
    }
    return category;
  }

  Future<void> deleteCategory(int id) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.categoriesEndpoint}/$id'),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);
  }

  Future<List<TransactionModel>> getTransactions() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.transactionsEndpoint),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response);
    final list = decoded is Map<String, dynamic> && decoded['data'] is List
        ? decoded['data'] as List
        : (decoded is List ? decoded : []);

    return list
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<TransactionModel> createTransaction(TransactionModel tx) async {
    final response = await http
        .post(
          Uri.parse(ApiConfig.transactionsEndpoint),
          headers: _headers(),
          body: jsonEncode(tx.toJson()),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response) as Map<String, dynamic>;
    final map = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return TransactionModel.fromJson(map);
  }

  Future<TransactionModel> updateTransaction(int id, TransactionModel tx) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.transactionsEndpoint}/$id'),
          headers: _headers(),
          body: jsonEncode(tx.toJson()),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response) as Map<String, dynamic>;
    final map = decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : decoded;
    return TransactionModel.fromJson(map);
  }

  Future<void> deleteTransaction(int id) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.transactionsEndpoint}/$id'),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);
  }

  Future getSummary() async {
    final response = await http
        .get(
          Uri.parse(ApiConfig.summaryEndpoint),
          headers: _headers(),
        )
        .timeout(_requestTimeout);
    _checkStatus(response);

    final decoded = _decodeBody(response);
    final map = decoded is Map<String, dynamic> &&
            decoded['data'] is Map<String, dynamic>
        ? decoded['data'] as Map<String, dynamic>
        : (decoded as Map<String, dynamic>? ?? {});

    double toDoubleVal(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '0') ?? 0.0;

    return {
      'ingresos': toDoubleVal(map['ingresos']),
      'egresos': toDoubleVal(map['egresos']),
      'balance': toDoubleVal(map['balance']),
    };
  }
}