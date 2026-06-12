import '../models/api_response.dart';
import '../models/goal_model.dart';
import '../services/goal_service.dart';

class GoalRepository {
  final GoalService _goalService;

  GoalRepository(this._goalService);

  Future<ApiResponse<List<GoalModel>>> getGoalsByUserId(String userId) {
    return _goalService.getGoalsByUserId(userId);
  }

  Future<ApiResponse<GoalModel>> addGoal(GoalModel goal) {
    return _goalService.addGoal(goal);
  }

  Future<ApiResponse<GoalModel>> updateGoal(GoalModel goal) {
    return _goalService.updateGoal(goal);
  }

  Future<ApiResponse<GoalModel>> addMoneyToGoal({
    required String goalId,
    required String walletId,
    required double amount,
  }) {
    return _goalService.addMoneyToGoal(
      goalId: goalId,
      walletId: walletId,
      amount: amount,
    );
  }

  Future<ApiResponse<bool>> deleteGoal(String goalId) {
    return _goalService.deleteGoal(goalId);
  }
}
