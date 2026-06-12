import 'model_enums.dart';

class WalletModel {
  final String id;
  final String userId;
  final String name;
  final WalletType type;
  final double balance;
  final String icon;
  final String color;
  final DateTime createdAt;

  const WalletModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.balance,
    required this.icon,
    required this.color,
    required this.createdAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: walletTypeFromString(json['type']?.toString() ?? 'other'),
      balance: (json['balance'] as num?)?.toDouble() ?? 0,
      icon: json['icon']?.toString() ?? 'wallet',
      color: json['color']?.toString() ?? '#009966',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'type': walletTypeToString(type),
      'balance': balance,
      'icon': icon,
      'color': color,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  WalletModel copyWith({
    String? id,
    String? userId,
    String? name,
    WalletType? type,
    double? balance,
    String? icon,
    String? color,
    DateTime? createdAt,
  }) {
    return WalletModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
