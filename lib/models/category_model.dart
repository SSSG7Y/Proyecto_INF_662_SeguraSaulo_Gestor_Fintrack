class CategoryModel {
  final int? id;
  final String name;
  final String? type;

  CategoryModel({
    this.id,
    required this.name,
    this.type,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      name: json['name']?.toString() ?? json['nombre']?.toString() ?? '',
      type: json['type']?.toString() ?? json['tipo']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    final normalizedType =
        (type != null && type!.trim().isNotEmpty) ? type!.trim() : 'general';
    return {
      'name': name,
      'type': normalizedType,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      type: map['type']?.toString(),
    );
  }
}