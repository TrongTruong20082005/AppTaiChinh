import '../models/api_response.dart';

class NotificationService {
  Future<ApiResponse<bool>> requestPermission() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return ApiResponse.success(
      data: true,
      message: 'Cấp quyền thông báo thành công',
    );
  }

  Future<ApiResponse<bool>> scheduleDailyExpenseReminder({
    required int hour,
    required int minute,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    return ApiResponse.success(
      data: true,
      message: 'Đã bật nhắc nhở chi tiêu hằng ngày',
    );
  }

  Future<ApiResponse<bool>> cancelAllNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return ApiResponse.success(
      data: true,
      message: 'Đã tắt toàn bộ thông báo',
    );
  }
}
