import '../models/api_response.dart';
import '../models/budget_model.dart';
import '../local/sqlite_database.dart';

class BudgetService {
  final SqliteDatabase _db;

  BudgetService({SqliteDatabase? database}) : _db = database ?? SqliteDatabase.instance;

  Future<ApiResponse<List<BudgetModel>>> getBudgetsByUserId(
    String userId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final budgets = _db.budgets
        .where((budget) => budget.userId == userId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return ApiResponse.success(
      data: budgets,
      message: 'Lấy danh sách ngân sách thành công',
    );
  }

  Future<ApiResponse<List<BudgetModel>>> getBudgetsByMonth({
    required String userId,
    required int month,
    required int year,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final budgets = _db.budgets.where((budget) {
      return budget.userId == userId &&
          budget.month == month &&
          budget.year == year;
    }).toList();

    return ApiResponse.success(
      data: budgets,
      message: 'Lấy ngân sách theo tháng thành công',
    );
  }

  Future<ApiResponse<BudgetModel>> addBudget(BudgetModel budget) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (budget.limitAmount <= 0) {
      return ApiResponse.error(message: 'Hạn mức ngân sách phải lớn hơn 0');
    }

    final existed = _db.budgets.any((item) {
      return item.userId == budget.userId &&
          item.categoryId == budget.categoryId &&
          item.month == budget.month &&
          item.year == budget.year;
    });

    if (existed) {
      return ApiResponse.error(
        message: 'Danh mục này đã có ngân sách trong tháng',
      );
    }

    final newBudget = budget.id.isEmpty
        ? budget.copyWith(
            id: _db.generateId('b'),
            createdAt: DateTime.now(),
          )
        : budget;

    _db.budgets.add(newBudget);
    await _db.save();

    return ApiResponse.success(
      data: newBudget,
      message: 'Thêm ngân sách thành công',
      statusCode: 201,
    );
  }

  Future<ApiResponse<BudgetModel>> updateBudget(BudgetModel budget) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (budget.limitAmount <= 0) {
      return ApiResponse.error(message: 'Hạn mức ngân sách phải lớn hơn 0');
    }

    final index = _db.budgets.indexWhere((item) => item.id == budget.id);

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ngân sách');
    }

    final existed = _db.budgets.any((item) {
      return item.id != budget.id &&
          item.userId == budget.userId &&
          item.categoryId == budget.categoryId &&
          item.month == budget.month &&
          item.year == budget.year;
    });

    if (existed) {
      return ApiResponse.error(message: 'Danh mục này đã có ngân sách trong tháng');
    }

    _db.budgets[index] = budget;
    await _db.save();

    return ApiResponse.success(
      data: budget,
      message: 'Cập nhật ngân sách thành công',
    );
  }

  Future<ApiResponse<bool>> deleteBudget(String budgetId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final beforeLength = _db.budgets.length;
    _db.budgets.removeWhere((budget) => budget.id == budgetId);

    if (_db.budgets.length == beforeLength) {
      return ApiResponse.error(message: 'Không tìm thấy ngân sách cần xóa');
    }
    await _db.save();

    return ApiResponse.success(
      data: true,
      message: 'Xóa ngân sách thành công',
    );
  }

  Future<ApiResponse<Map<String, double>>> getBudgetSummary(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final userBudgets = _db.budgets.where((budget) => budget.userId == userId);

    final totalLimit = userBudgets.fold<double>(
      0,
      (sum, budget) => sum + budget.limitAmount,
    );

    final totalSpent = userBudgets.fold<double>(
      0,
      (sum, budget) => sum + budget.spentAmount,
    );

    return ApiResponse.success(
      data: {
        'totalLimit': totalLimit,
        'totalSpent': totalSpent,
        'remainingAmount': totalLimit - totalSpent,
      },
      message: 'Tính tổng ngân sách thành công',
    );
  }
}
