class CategoryModel {
  final int? id;
  final String name;
  final String? type;
  final String? color;

  CategoryModel({
    this.id,
    required this.name,
    this.type,
    this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final map = json['data'] is Map<String, dynamic> ? json['data'] : json;
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      type: map['type']?.toString(),
      color: map['color']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name.isNotEmpty) 'name': name,
      if (type != null && type!.isNotEmpty) 'type': type,
      if (color != null && color!.isNotEmpty) 'color': color,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'color': color,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name']?.toString() ?? '',
      type: map['type']?.toString(),
      color: map['color']?.toString(),
    );
  }
}