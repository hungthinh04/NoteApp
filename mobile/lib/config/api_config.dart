import 'package:dio/dio.dart';
import 'app_config.dart';

class ApiConfig {
  static Dio createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBase,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Interceptors
    dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));

    // Error interceptor
    dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        // Lỗi sẽ được xử lý trong service
        // Interceptor chỉ log hoặc thêm thông tin vào error nếu cần
        return handler.next(error);
      },
    ));

    return dio;
  }
}
