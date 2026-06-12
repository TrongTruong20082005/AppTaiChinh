import '../models/api_response.dart';
import '../models/category_model.dart';
import '../models/model_enums.dart';
import '../models/transaction_model.dart';
import '../local/sqlite_database.dart';

class TransactionService {
  final SqliteDatabase _db;

  TransactionService({SqliteDatabase? database})
      : _db = database ?? SqliteDatabase.instance;

  Future<ApiResponse<List<CategoryModel>>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return ApiResponse.success(
      data: List<CategoryModel>.from(_db.categories),
      message: 'Lấy danh mục thành công',
    );
  }

  Future<ApiResponse<List<CategoryModel>>> getCategoriesByType(
    TransactionType type,
  ) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final categories = _db.categories
        .where((category) => category.type == type)
        .toList();

    return ApiResponse.success(
      data: categories,
      message: 'Lấy danh mục theo loại thành công',
    );
  }

  Future<ApiResponse<List<TransactionModel>>> getTransactionsByUserId(
    String userId,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final transactions = _db.transactions
        .where((transaction) => transaction.userId == userId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ApiResponse.success(
      data: transactions,
      message: 'Lấy danh sách giao dịch thành công',
    );
  }

  Future<ApiResponse<List<TransactionModel>>> getTransactionsByMonth({
    required String userId,
    required int month,
    required int year,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final transactions = _db.transactions.where((transaction) {
      return transaction.userId == userId &&
          transaction.date.month == month &&
          transaction.date.year == year;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return ApiResponse.success(
      data: transactions,
      message: 'Lấy giao dịch theo tháng thành công',
    );
  }

  Future<ApiResponse<TransactionModel>> addTransaction(
    TransactionModel transaction,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (transaction.amount <= 0) {
      return ApiResponse.error(message: 'Số tiền phải lớn hơn 0');
    }

    final walletIndex = _db.wallets.indexWhere(
      (wallet) => wallet.id == transaction.walletId,
    );

    if (walletIndex == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ví');
    }

    final categoryExists = _db.categories.any(
      (category) => category.id == transaction.categoryId,
    );

    if (!categoryExists) {
      return ApiResponse.error(message: 'Không tìm thấy danh mục');
    }

    final wallet = _db.wallets[walletIndex];
    if (transaction.type == TransactionType.expense && transaction.amount > wallet.balance) {
      return ApiResponse.error(message: 'Số dư ví không đủ để thực hiện giao dịch');
    }

    final newTransaction = transaction.id.isEmpty
        ? transaction.copyWith(
            id: _db.generateId('t'),
            createdAt: DateTime.now(),
          )
        : transaction;

    _db.transactions.add(newTransaction);
    _applyTransactionToWallet(newTransaction);
    _applyTransactionToBudget(newTransaction);
    await _db.save();

    return ApiResponse.success(
      data: newTransaction,
      message: 'Thêm giao dịch thành công',
      statusCode: 201,
    );
  }

  Future<ApiResponse<TransactionModel>> updateTransaction(
    TransactionModel transaction,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _db.transactions.indexWhere(
      (item) => item.id == transaction.id,
    );

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy giao dịch');
    }

    final oldTransaction = _db.transactions[index];

    _revertTransactionFromWallet(oldTransaction);
    _revertTransactionFromBudget(oldTransaction);
    _db.transactions[index] = transaction;
    _applyTransactionToWallet(transaction);
    _applyTransactionToBudget(transaction);
    await _db.save();

    return ApiResponse.success(
      data: transaction,
      message: 'Cập nhật giao dịch thành công',
    );
  }

  Future<ApiResponse<bool>> deleteTransaction(String transactionId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _db.transactions.indexWhere(
      (transaction) => transaction.id == transactionId,
    );

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy giao dịch cần xóa');
    }

    final transaction = _db.transactions[index];
    _revertTransactionFromWallet(transaction);
    _revertTransactionFromBudget(transaction);
    _db.transactions.removeAt(index);
    await _db.save();

    return ApiResponse.success(
      data: true,
      message: 'Xóa giao dịch thành công',
    );
  }

  Future<ApiResponse<double>> getTotalIncome(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final total = _db.transactions
        .where(
          (transaction) =>
              transaction.userId == userId &&
              transaction.type == TransactionType.income,
        )
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    return ApiResponse.success(
      data: total,
      message: 'Tính tổng thu nhập thành công',
    );
  }

  Future<ApiResponse<double>> getTotalExpense(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final total = _db.transactions
        .where(
          (transaction) =>
              transaction.userId == userId &&
              transaction.type == TransactionType.expense,
        )
        .fold<double>(0, (sum, transaction) => sum + transaction.amount);

    return ApiResponse.success(
      data: total,
      message: 'Tính tổng chi tiêu thành công',
    );
  }


  void _applyTransactionToBudget(TransactionModel transaction) {
    if (transaction.type != TransactionType.expense) return;
    final budgetIndex = _db.budgets.indexWhere((budget) {
      return budget.userId == transaction.userId &&
          budget.categoryId == transaction.categoryId &&
          budget.month == transaction.date.month &&
          budget.year == transaction.date.year;
    });
    if (budgetIndex == -1) return;
    final budget = _db.budgets[budgetIndex];
    _db.budgets[budgetIndex] = budget.copyWith(
      spentAmount: budget.spentAmount + transaction.amount,
    );
  }

  void _revertTransactionFromBudget(TransactionModel transaction) {
    if (transaction.type != TransactionType.expense) return;
    final budgetIndex = _db.budgets.indexWhere((budget) {
      return budget.userId == transaction.userId &&
          budget.categoryId == transaction.categoryId &&
          budget.month == transaction.date.month &&
          budget.year == transaction.date.year;
    });
    if (budgetIndex == -1) return;
    final budget = _db.budgets[budgetIndex];
    final newSpent = budget.spentAmount - transaction.amount;
    _db.budgets[budgetIndex] = budget.copyWith(
      spentAmount: newSpent < 0 ? 0 : newSpent,
    );
  }

  double _signedAmount(TransactionModel transaction) {
    if (transaction.type == TransactionType.income) {
      return transaction.amount;
    }

    return -transaction.amount;
  }

  void _applyTransactionToWallet(TransactionModel transaction) {
    final walletIndex = _db.wallets.indexWhere(
      (wallet) => wallet.id == transaction.walletId,
    );

    if (walletIndex == -1) return;

    final wallet = _db.wallets[walletIndex];
    _db.wallets[walletIndex] = wallet.copyWith(
      balance: wallet.balance + _signedAmount(transaction),
    );
  }

  void _revertTransactionFromWallet(TransactionModel transaction) {
    final walletIndex = _db.wallets.indexWhere(
      (wallet) => wallet.id == transaction.walletId,
    );

    if (walletIndex == -1) return;

    final wallet = _db.wallets[walletIndex];
    _db.wallets[walletIndex] = wallet.copyWith(
      balance: wallet.balance - _signedAmount(transaction),
    );
  }
}
