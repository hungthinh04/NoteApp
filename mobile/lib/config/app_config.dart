class AppConfig {
  // Base URL của backend API
  static const String baseUrl = 'http://192.168.1.2:5000';

  // API Endpoints
  static const String apiBase = '$baseUrl/api';

  // Health Check
  static const String healthEndpoint = '$baseUrl/health';

  // Auth API
  static const String authEndpoint = '$apiBase/auth';

  // Notes API
  static const String notesEndpoint = '$apiBase/notes';

  // Tags API
  static const String tagsEndpoint = '$apiBase/tags';

  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // App Settings
  static const String appName = 'NoteBook';
  static const String appVersion = '1.0.0';
}
