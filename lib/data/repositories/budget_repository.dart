import '../models/api_response.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';

class BudgetRepository {
  final BudgetService _budgetService;

  BudgetRepository(this._budgetService);

  Future<ApiResponse<List<BudgetModel>>> getBudgetsByUserId(String userId) {
    return _budgetService.getBudgetsByUserId(userId);
  }

  Future<ApiResponse<List<BudgetModel>>> getBudgetsByMonth({
    required String userId,
    required int month,
    required int year,
  }) {
    return _budgetService.getBudgetsByMonth(
      userId: userId,
      month: month,
      year: year,
    );
  }

  Future<ApiResponse<BudgetModel>> addBudget(BudgetModel budget) {
    return _budgetService.addBudget(budget);
  }

  Future<ApiResponse<BudgetModel>> updateBudget(BudgetModel budget) {
    return _budgetService.updateBudget(budget);
  }

  Future<ApiResponse<bool>> deleteBudget(String budgetId) {
    return _budgetService.deleteBudget(budgetId);
  }

  Future<ApiResponse<Map<String, double>>> getBudgetSummary(String userId) {
    return _budgetService.getBudgetSummary(userId);
  }
}
