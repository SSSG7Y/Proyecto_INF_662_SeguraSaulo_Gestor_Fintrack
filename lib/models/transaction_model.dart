class TransactionModel {
  final int? id;
  final int categoryId;
  final String? categoryName;
  final String type;
  final double amount;
  final String date;

  TransactionModel({
    this.id,
    required this.categoryId,
    this.categoryName,
    required this.type,
    required this.amount,
    required this.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final map = json['data'] is Map<String, dynamic> ? json['data'] : json;
    final rawAmount = map['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;

    return TransactionModel(
      id: map['id'] as int?,
      categoryId: (map['category_id'] as num?)?.toInt() ??
          int.tryParse(map['category_id']?.toString() ?? '0') ??
          0,
      categoryName: map['category_name']?.toString(),
      type: map['type']?.toString() ?? 'egreso',
      amount: parsedAmount,
      date: map['date']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'type': type,
      'amount': amount,
      'date': date,
    };
  }

  // Para persistencia local en SQLite (sqflite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'type': type,
      'amount': amount,
      'date': date,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    final rawAmount = map['amount'];
    final parsedAmount = rawAmount is num
        ? rawAmount.toDouble()
        : double.tryParse(rawAmount?.toString() ?? '0') ?? 0.0;

    return TransactionModel(
      id: map['id'] as int?,
      categoryId: (map['category_id'] as num?)?.toInt() ?? 0,
      categoryName: map['category_name']?.toString(),
      type: map['type']?.toString() ?? 'egreso',
      amount: parsedAmount,
      date: map['date']?.toString() ?? '',
    );
  }
}