import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../config/app_config.dart';
import '../models/note_model.dart';

class NoteService {
  late final Dio _dio;

  NoteService(String? token) {
    _dio = ApiConfig.createDio();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<List<NoteModel>> getNotes({
    String? search,
    String? tag,
    bool? trash,
    bool? pinned,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (search != null && search.isNotEmpty) queryParams['search'] = search;
      if (tag != null) queryParams['tag'] = tag;
      if (trash != null) queryParams['trash'] = trash.toString();
      if (pinned != null) queryParams['pinned'] = pinned.toString();

      final response = await _dio.get(
        '${AppConfig.apiBase}/notes',
        queryParameters: queryParams,
      );
      if (response.data['status'] == 'success') {
        final data = response.data['data'] as List;
        return data.map((json) => NoteModel.fromJson(json)).toList();
      }
      throw Exception('Lỗi khi lấy dữ liệu');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<NoteModel> getNoteById(String id) async {
    try {
      final response = await _dio.get('${AppConfig.apiBase}/notes/$id');
      if (response.data['status'] == 'success') {
        return NoteModel.fromJson(response.data['data']);
      }
      throw Exception('Lỗi khi lấy dữ liệu');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<NoteModel> createNote(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        '${AppConfig.apiBase}/notes',
        data: data,
      );
      if (response.data['status'] == 'success') {
        return NoteModel.fromJson(response.data['data']);
      }
      throw Exception('Lỗi khi tạo ghi chú');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<NoteModel> updateNote(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        '${AppConfig.apiBase}/notes/$id',
        data: data,
      );
      if (response.data['status'] == 'success') {
        return NoteModel.fromJson(response.data['data']);
      }
      throw Exception('Lỗi khi cập nhật ghi chú');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> togglePin(String id) async {
    try {
      await _dio.patch('${AppConfig.apiBase}/notes/$id/pin');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await _dio.patch('${AppConfig.apiBase}/notes/$id/delete');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreNote(String id) async {
    try {
      await _dio.patch('${AppConfig.apiBase}/notes/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deletePermanent(String id) async {
    try {
      await _dio.delete('${AppConfig.apiBase}/notes/$id');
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

