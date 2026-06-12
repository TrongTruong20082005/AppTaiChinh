import '../models/api_response.dart';
import '../models/wallet_model.dart';
import '../local/sqlite_database.dart';

class WalletService {
  final SqliteDatabase _db;

  WalletService({SqliteDatabase? database}) : _db = database ?? SqliteDatabase.instance;

  Future<ApiResponse<List<WalletModel>>> getWalletsByUserId(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final wallets = _db.wallets
        .where((wallet) => wallet.userId == userId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return ApiResponse.success(
      data: wallets,
      message: 'Lấy danh sách ví thành công',
    );
  }

  Future<ApiResponse<WalletModel>> getWalletById(String walletId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = _db.wallets.indexWhere((wallet) => wallet.id == walletId);

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ví');
    }

    return ApiResponse.success(
      data: _db.wallets[index],
      message: 'Lấy thông tin ví thành công',
    );
  }

  Future<ApiResponse<WalletModel>> addWallet(WalletModel wallet) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (wallet.name.trim().isEmpty) {
      return ApiResponse.error(message: 'Tên ví không được để trống');
    }

    if (wallet.balance < 0) {
      return ApiResponse.error(message: 'Số dư không được âm');
    }

    final newWallet = wallet.id.isEmpty
        ? wallet.copyWith(
            id: _db.generateId('w'),
            createdAt: DateTime.now(),
          )
        : wallet;

    _db.wallets.add(newWallet);
    await _db.save();

    return ApiResponse.success(
      data: newWallet,
      message: 'Thêm ví thành công',
      statusCode: 201,
    );
  }

  Future<ApiResponse<WalletModel>> updateWallet(WalletModel wallet) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final index = _db.wallets.indexWhere((item) => item.id == wallet.id);

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ví cần cập nhật');
    }

    _db.wallets[index] = wallet;
    await _db.save();

    return ApiResponse.success(
      data: wallet,
      message: 'Cập nhật ví thành công',
    );
  }

  Future<ApiResponse<bool>> deleteWallet(String walletId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final hasTransaction = _db.transactions.any(
      (transaction) => transaction.walletId == walletId,
    );

    if (hasTransaction) {
      return ApiResponse.error(
        message: 'Không thể xóa ví đã có giao dịch',
      );
    }

    final beforeLength = _db.wallets.length;
    _db.wallets.removeWhere((wallet) => wallet.id == walletId);

    if (_db.wallets.length == beforeLength) {
      return ApiResponse.error(message: 'Không tìm thấy ví cần xóa');
    }
    await _db.save();

    return ApiResponse.success(
      data: true,
      message: 'Xóa ví thành công',
    );
  }

  Future<ApiResponse<double>> getTotalBalance(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final total = _db.wallets
        .where((wallet) => wallet.userId == userId)
        .fold<double>(0, (sum, wallet) => sum + wallet.balance);

    return ApiResponse.success(
      data: total,
      message: 'Tính tổng số dư thành công',
    );
  }

  Future<ApiResponse<WalletModel>> changeWalletBalance({
    required String walletId,
    required double amount,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final index = _db.wallets.indexWhere((wallet) => wallet.id == walletId);

    if (index == -1) {
      return ApiResponse.error(message: 'Không tìm thấy ví');
    }

    final wallet = _db.wallets[index];
    final updatedWallet = wallet.copyWith(
      balance: wallet.balance + amount,
    );

    _db.wallets[index] = updatedWallet;
    await _db.save();

    return ApiResponse.success(
      data: updatedWallet,
      message: 'Cập nhật số dư ví thành công',
    );
  }
}
