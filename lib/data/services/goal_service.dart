import '../models/api_response.dart';
import '../models/category_model.dart';
import '../models/goal_model.dart';
import '../models/model_enums.dart';
import '../models/transaction_model.dart';
import '../local/sqlite_database.dart';
import 'transaction_service.dart';

class GoalService {
  final SqliteDatabase _db;

  GoalService({SqliteDatabase? database}) : _db = database ?? SqliteDatabase.instance;

  static const String _goalSavingCategoryId = 'c_goal_saving';

  Future<ApiResponse<List<GoalModel>>> getGoalsByUserId(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final goals = _db.goals
        .where((goal) => goal.userId == userId)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));

    return ApiResponse.success(
      data: goals,
      message: 'Lấy danh sách mục tiêu thành công',
    );
  }

  Future<ApiResponse<GoalModel>> addGoal(GoalModel goal) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (goal.name.trim().isEmpty) {
      return ApiResponse.error(message: 'Tên mục tiêu không được để trống');
    }

    if (goal.targetAmount <= 0) {
      return ApiResponse.error(message: 'Số tiền mục tiêu phải lớn hơn 0');
    }

    final newGoal = goal.id.isEmpty
        ? goal.copyWith(
            id: _db.generateId('g'),
            createdAt: DateTime.now(),
          )
        : goal;

    _db.goals.add(newGoal);
    await _db.save();

    return ApiResponse.success(
      data: newGoal,
      message: 'Thêm mục tiêu thành công',
      statusCode: 201,
    );
  }

  Future<ApiResponse<GoalModel>> updateGoal(GoalModel goal) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _db.goals.indexWhere((item) => item.id == goal.id);

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy mục tiêu');
    }

    _db.goals[index] = goal;
    await _db.save();

    return ApiResponse.success(
      data: goal,
      message: 'Cập nhật mục tiêu thành công',
    );
  }

  /// Thêm tiền vào mục tiêu tiết kiệm.
  ///
  /// Luồng đúng của chức năng này:
  /// 1. Người dùng chọn ví nguồn và nhập số tiền.
  /// 2. App kiểm tra ví còn đủ số dư hay không.
  /// 3. App tạo một giao dịch chi tiêu loại "Tiết kiệm mục tiêu" để trừ tiền khỏi ví.
  /// 4. App cộng số tiền đó vào currentAmount của mục tiêu.
  /// 5. Tất cả thay đổi được lưu vào SQLite.
  Future<ApiResponse<GoalModel>> addMoneyToGoal({
    required String goalId,
    required String walletId,
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (amount <= 0) {
      return ApiResponse.error(message: 'Số tiền thêm vào phải lớn hơn 0');
    }

    final goalIndex = _db.goals.indexWhere((goal) => goal.id == goalId);

    if (goalIndex == -1) {
      return ApiResponse.error(message: 'Không tìm thấy mục tiêu');
    }

    final goal = _db.goals[goalIndex];
    final walletIndex = _db.wallets.indexWhere(
      (wallet) => wallet.id == walletId && wallet.userId == goal.userId,
    );

    if (walletIndex == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ví nguồn');
    }

    final wallet = _db.wallets[walletIndex];
    if (amount > wallet.balance) {
      return ApiResponse.error(message: 'Số dư ví không đủ để thêm vào mục tiêu');
    }

    if (goal.remainingAmount <= 0) {
      return ApiResponse.error(message: 'Mục tiêu này đã hoàn thành');
    }

    if (amount > goal.remainingAmount) {
      return ApiResponse.error(message: 'Số tiền thêm vào không được vượt quá số tiền còn thiếu');
    }

    _ensureGoalSavingCategory();

    final now = DateTime.now();
    final transaction = TransactionModel(
      id: '',
      userId: goal.userId,
      walletId: walletId,
      categoryId: _goalSavingCategoryId,
      title: 'Tiết kiệm: ${goal.name}',
      type: TransactionType.expense,
      amount: amount,
      date: now,
      note: 'GOAL_SAVING|${goal.id}|${goal.name}',
      createdAt: now,
    );

    final transactionResponse = await TransactionService(database: _db).addTransaction(transaction);
    if (!transactionResponse.success) {
      return ApiResponse.error(message: transactionResponse.message);
    }

    final updatedGoal = goal.copyWith(
      currentAmount: goal.currentAmount + amount,
    );

    _db.goals[goalIndex] = updatedGoal;
    await _db.save();

    return ApiResponse.success(
      data: updatedGoal,
      message: 'Đã thêm tiền vào mục tiêu và trừ số dư ví',
    );
  }

  void _ensureGoalSavingCategory() {
    final exists = _db.categories.any((category) => category.id == _goalSavingCategoryId);
    if (exists) return;

    _db.categories.add(
      const CategoryModel(
        id: _goalSavingCategoryId,
        name: 'Tiết kiệm mục tiêu',
        type: TransactionType.expense,
        icon: 'savings',
        color: '#009966',
      ),
    );
  }

  Future<ApiResponse<bool>> deleteGoal(String goalId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final beforeLength = _db.goals.length;
    _db.goals.removeWhere((goal) => goal.id == goalId);

    if (_db.goals.length == beforeLength) {
      return ApiResponse.error(message: 'Không tìm thấy mục tiêu cần xóa');
    }
    await _db.save();

    return ApiResponse.success(
      data: true,
      message: 'Xóa mục tiêu thành công',
    );
  }
}
