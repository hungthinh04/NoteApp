import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../config/app_config.dart';
import '../models/user_model.dart';

class AuthService {
  late final Dio _dio;

  AuthService() {
    _dio = ApiConfig.createDio();
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    try {
      final response = await _dio.post(
        '${AppConfig.apiBase}/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );
      if (response.data['status'] == 'success') {
        final user = UserModel.fromJson(response.data['data']['user']);
        final token = response.data['data']['token'];
        return {'success': true, 'user': user, 'token': token};
      }
      throw Exception('Lỗi khi đăng ký');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '${AppConfig.apiBase}/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      if (response.data['status'] == 'success') {
        final user = UserModel.fromJson(response.data['data']['user']);
        final token = response.data['data']['token'];
        return {'success': true, 'user': user, 'token': token};
      }
      throw Exception('Lỗi khi đăng nhập');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> getMe(String token) async {
    try {
      _dio.options.headers['Authorization'] = 'Bearer $token';
      final response = await _dio.get('${AppConfig.apiBase}/auth/me');
      if (response.data['status'] == 'success') {
        return UserModel.fromJson(response.data['data']['user']);
      }
      throw Exception('Lỗi khi lấy thông tin');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException error) {
    if (error.response != null) {
      final message = error.response?.data['message'] ?? error.message;
      return Exception(message);
    } else {
      return Exception('Không thể kết nối đến server');
    }
  }
}

