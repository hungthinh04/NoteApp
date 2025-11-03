import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../config/app_config.dart';
import '../models/tag_model.dart';

class TagService {
  late final Dio _dio;

  TagService(String? token) {
    _dio = ApiConfig.createDio();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<List<TagModel>> getTags() async {
    try {
      final response = await _dio.get('${AppConfig.apiBase}/tags');
      if (response.data['status'] == 'success') {
        final data = response.data['data'] as List;
        return data.map((json) => TagModel.fromJson(json)).toList();
      }
      throw Exception('Lỗi khi lấy tags');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<TagModel> createTag(String name, String color) async {
    try {
      final response = await _dio.post(
        '${AppConfig.apiBase}/tags',
        data: {'name': name, 'color': color},
      );
      if (response.data['status'] == 'success') {
        return TagModel.fromJson(response.data['data']);
      }
      throw Exception('Lỗi khi tạo tag');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<TagModel> updateTag(String id, {String? name, String? color}) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (color != null) data['color'] = color;

      final response = await _dio.patch(
        '${AppConfig.apiBase}/tags/$id',
        data: data,
      );
      if (response.data['status'] == 'success') {
        return TagModel.fromJson(response.data['data']);
      }
      throw Exception('Lỗi khi cập nhật tag');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteTag(String id) async {
    try {
      await _dio.delete('${AppConfig.apiBase}/tags/$id');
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

