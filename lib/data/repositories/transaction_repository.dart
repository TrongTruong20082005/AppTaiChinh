import '../models/api_response.dart';
import '../models/category_model.dart';
import '../models/model_enums.dart';
import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionRepository {
  final TransactionService _transactionService;

  TransactionRepository(this._transactionService);

  Future<ApiResponse<List<CategoryModel>>> getCategories() {
    return _transactionService.getCategories();
  }

  Future<ApiResponse<List<CategoryModel>>> getCategoriesByType(
    TransactionType type,
  ) {
    return _transactionService.getCategoriesByType(type);
  }

  Future<ApiResponse<List<TransactionModel>>> getTransactionsByUserId(
    String userId,
  ) {
    return _transactionService.getTransactionsByUserId(userId);
  }

  Future<ApiResponse<List<TransactionModel>>> getTransactionsByMonth({
    required String userId,
    required int month,
    required int year,
  }) {
    return _transactionService.getTransactionsByMonth(
      userId: userId,
      month: month,
      year: year,
    );
  }

  Future<ApiResponse<TransactionModel>> addTransaction(
    TransactionModel transaction,
  ) {
    return _transactionService.addTransaction(transaction);
  }

  Future<ApiResponse<TransactionModel>> updateTransaction(
    TransactionModel transaction,
  ) {
    return _transactionService.updateTransaction(transaction);
  }

  Future<ApiResponse<bool>> deleteTransaction(String transactionId) {
    return _transactionService.deleteTransaction(transactionId);
  }

  Future<ApiResponse<double>> getTotalIncome(String userId) {
    return _transactionService.getTotalIncome(userId);
  }

  Future<ApiResponse<double>> getTotalExpense(String userId) {
    return _transactionService.getTotalExpense(userId);
  }
}
