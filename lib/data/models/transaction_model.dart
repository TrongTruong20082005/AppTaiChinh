import 'model_enums.dart';

class TransactionModel {
  final String id;
  final String userId;
  final String walletId;
  final String categoryId;
  final String title;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String note;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.walletId,
    required this.categoryId,
    required this.title,
    required this.type,
    required this.amount,
    required this.date,
    required this.note,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      walletId: json['walletId']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      type: transactionTypeFromString(json['type']?.toString() ?? 'expense'),
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      note: json['note']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'walletId': walletId,
      'categoryId': categoryId,
      'title': title,
      'type': transactionTypeToString(type),
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? userId,
    String? walletId,
    String? categoryId,
    String? title,
    TransactionType? type,
    double? amount,
    DateTime? date,
    String? note,
    DateTime? createdAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
