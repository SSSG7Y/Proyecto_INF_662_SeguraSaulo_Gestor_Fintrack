class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  static const String loginEndpoint = '$baseUrl/login';
  static const String logoutEndpoint = '$baseUrl/logout';
  static const String categoriesEndpoint = '$baseUrl/categories';
  static const String transactionsEndpoint = '$baseUrl/transactions';
  static const String summaryEndpoint = '$baseUrl/summary';
}