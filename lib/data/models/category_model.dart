import 'model_enums.dart';

class CategoryModel {
  final String id;
  final String name;
  final TransactionType type;
  final String icon;
  final String color;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: transactionTypeFromString(json['type']?.toString() ?? 'expense'),
      icon: json['icon']?.toString() ?? 'category',
      color: json['color']?.toString() ?? '#009966',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': transactionTypeToString(type),
      'icon': icon,
      'color': color,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? name,
    TransactionType? type,
    String? icon,
    String? color,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      color: color ?? this.color,
    );
  }
}
