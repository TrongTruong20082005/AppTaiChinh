class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final int statusCode;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode = 200,
  });

  factory ApiResponse.success({
    required T data,
    String message = 'Thành công',
    int statusCode = 200,
  }) {
    return ApiResponse<T>(
      success: true,
      message: message,
      data: data,
      statusCode: statusCode,
    );
  }

  factory ApiResponse.error({
    required String message,
    int statusCode = 400,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      data: null,
      statusCode: statusCode,
    );
  }

  Map<String, dynamic> toJson([Object? Function(T data)? dataToJson]) {
    return {
      'success': success,
      'message': message,
      'statusCode': statusCode,
      'data': data == null
          ? null
          : dataToJson != null
              ? dataToJson(data as T)
              : data,
    };
  }
}
