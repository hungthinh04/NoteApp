import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import '../config/api_config.dart';
import '../config/app_config.dart';

class ExportService {
  late final Dio _dio;

  ExportService(String? token) {
    _dio = ApiConfig.createDio();
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
    _dio.options.responseType = ResponseType.bytes;
  }

  Future<void> exportMarkdown(String noteId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.apiBase}/notes/$noteId/export/md',
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/note_$noteId.md');
      await file.writeAsBytes(response.data);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Xuất ghi chú dưới dạng Markdown',
      );
    } catch (e) {
      throw Exception('Lỗi khi xuất Markdown: ${e.toString()}');
    }
  }

  Future<void> exportHTML(String noteId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.apiBase}/notes/$noteId/export/html',
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/note_$noteId.html');
      await file.writeAsBytes(response.data);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Xuất ghi chú dưới dạng HTML',
      );
    } catch (e) {
      throw Exception('Lỗi khi xuất HTML: ${e.toString()}');
    }
  }

  Future<void> exportPDF(String noteId) async {
    try {
      final response = await _dio.get(
        '${AppConfig.apiBase}/notes/$noteId/export/pdf',
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/note_$noteId.pdf');
      await file.writeAsBytes(response.data);

      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Xuất ghi chú dưới dạng PDF',
      );
    } catch (e) {
      throw Exception('Lỗi khi xuất PDF: ${e.toString()}');
    }
  }
}

