class BudgetModel {
  final String id;
  final String userId;
  final String categoryId;
  final double limitAmount;
  final double spentAmount;
  final int month;
  final int year;
  final DateTime createdAt;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.limitAmount,
    required this.spentAmount,
    required this.month,
    required this.year,
    required this.createdAt,
  });

  double get percent {
    if (limitAmount <= 0) return 0;
    return spentAmount / limitAmount;
  }

  double get remainingAmount {
    final remaining = limitAmount - spentAmount;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isOverBudget {
    return spentAmount > limitAmount;
  }

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      categoryId: json['categoryId']?.toString() ?? '',
      limitAmount: (json['limitAmount'] as num?)?.toDouble() ?? 0,
      spentAmount: (json['spentAmount'] as num?)?.toDouble() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? DateTime.now().month,
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'categoryId': categoryId,
      'limitAmount': limitAmount,
      'spentAmount': spentAmount,
      'month': month,
      'year': year,
      'percent': percent,
      'remainingAmount': remainingAmount,
      'isOverBudget': isOverBudget,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  BudgetModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? limitAmount,
    double? spentAmount,
    int? month,
    int? year,
    DateTime? createdAt,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      limitAmount: limitAmount ?? this.limitAmount,
      spentAmount: spentAmount ?? this.spentAmount,
      month: month ?? this.month,
      year: year ?? this.year,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
