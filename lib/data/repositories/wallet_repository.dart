import '../models/api_response.dart';
import '../models/wallet_model.dart';
import '../services/wallet_service.dart';

class WalletRepository {
  final WalletService _walletService;

  WalletRepository(this._walletService);

  Future<ApiResponse<List<WalletModel>>> getWalletsByUserId(String userId) {
    return _walletService.getWalletsByUserId(userId);
  }

  Future<ApiResponse<WalletModel>> getWalletById(String walletId) {
    return _walletService.getWalletById(walletId);
  }

  Future<ApiResponse<WalletModel>> addWallet(WalletModel wallet) {
    return _walletService.addWallet(wallet);
  }

  Future<ApiResponse<WalletModel>> updateWallet(WalletModel wallet) {
    return _walletService.updateWallet(wallet);
  }

  Future<ApiResponse<bool>> deleteWallet(String walletId) {
    return _walletService.deleteWallet(walletId);
  }

  Future<ApiResponse<double>> getTotalBalance(String userId) {
    return _walletService.getTotalBalance(userId);
  }

  Future<ApiResponse<WalletModel>> changeWalletBalance({
    required String walletId,
    required double amount,
  }) {
    return _walletService.changeWalletBalance(
      walletId: walletId,
      amount: amount,
    );
  }
}
