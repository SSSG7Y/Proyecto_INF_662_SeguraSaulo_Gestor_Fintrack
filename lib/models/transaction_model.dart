class TransactionModel {
  final int? id;
  final int? categoryId;
  final String? categoryName;
  final String? name;
  final String? description;
  final String type; // 'ingreso' | 'egreso' | 'ahorro'
  final double amount;
  final String date;
  final String? time;

  TransactionModel({
    this.id,
    this.categoryId,
    this.categoryName,
    this.name,
    this.description,
    required this.type,
    required this.amount,
    required this.date,
    this.time,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['date']?.toString() ?? '';
    final createdAt = json['created_at']?.toString() ?? '';

    String parsedDate = rawDate;
    String? parsedTime;

    for (final sep in [' ', 'T']) {
      if (rawDate.contains(sep)) {
        final parts = rawDate.split(sep);
        parsedDate = parts.first;
        if (parts.length > 1 && parts[1].length >= 5) {
          parsedTime = parts[1].substring(0, 5);
        }
        break;
      }
    }

    if (parsedTime == null && createdAt.isNotEmpty) {
      for (final sep in ['T', ' ']) {
        if (createdAt.contains(sep)) {
          final parts = createdAt.split(sep);
          if (parts.length > 1 && parts[1].length >= 5) {
            parsedTime = parts[1].substring(0, 5);
          }
          break;
        }
      }
    }

    final catObj = json['category'];
    return TransactionModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      categoryId: json['category_id'] is int
          ? json['category_id'] as int
          : int.tryParse(json['category_id']?.toString() ?? ''),
      categoryName: catObj is Map<String, dynamic>
          ? catObj['name']?.toString()
          : json['category_name']?.toString(),
      name: json['name']?.toString(),
      description: json['description']?.toString(),
      type: json['type']?.toString() ?? 'egreso',
      amount: json['amount'] is num
          ? (json['amount'] as num).toDouble()
          : double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      date: parsedDate,
      time: parsedTime,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'type': type,
      'amount': amount,
      'date': date,
    };
    if (categoryId != null) {
      map['category_id'] = categoryId;
    }
    if (name != null && name!.trim().isNotEmpty) {
      map['name'] = name!.trim();
    }
    if (description != null && description!.trim().isNotEmpty) {
      map['description'] = description!.trim();
    }
    return map;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'category_name': categoryName,
      'name': name,
      'description': description,
      'type': type,
      'amount': amount,
      'date': date,
      'time': time,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int?,
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name']?.toString(),
      name: map['name']?.toString(),
      description: map['description']?.toString(),
      type: map['type']?.toString() ?? 'egreso',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      date: map['date']?.toString() ?? '',
      time: map['time']?.toString(),
    );
  }
}