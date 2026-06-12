import '../models/api_response.dart';
import '../local/sqlite_database.dart';

class FirestoreService {
  final SqliteDatabase _db;

  FirestoreService({SqliteDatabase? database}) : _db = database ?? SqliteDatabase.instance;

  Future<ApiResponse<List<Map<String, dynamic>>>> getCollection(
    String collectionName,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    switch (collectionName) {
      case 'users':
        return ApiResponse.success(
          data: _db.users.map((item) => item.toJson()).toList(),
          message: 'Lấy collection users thành công',
        );
      case 'wallets':
        return ApiResponse.success(
          data: _db.wallets.map((item) => item.toJson()).toList(),
          message: 'Lấy collection wallets thành công',
        );
      case 'categories':
        return ApiResponse.success(
          data: _db.categories.map((item) => item.toJson()).toList(),
          message: 'Lấy collection categories thành công',
        );
      case 'transactions':
        return ApiResponse.success(
          data: _db.transactions.map((item) => item.toJson()).toList(),
          message: 'Lấy collection transactions thành công',
        );
      case 'budgets':
        return ApiResponse.success(
          data: _db.budgets.map((item) => item.toJson()).toList(),
          message: 'Lấy collection budgets thành công',
        );
      case 'goals':
        return ApiResponse.success(
          data: _db.goals.map((item) => item.toJson()).toList(),
          message: 'Lấy collection goals thành công',
        );
      default:
        return ApiResponse.error(message: 'Collection không tồn tại');
    }
  }
}
