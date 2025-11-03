# NoteBook Mobile App

Flutter application chuyên nghiệp kết nối với backend API.

## 🚀 Cài đặt

1. Đảm bảo Flutter đã được cài đặt:

```bash
flutter --version
```

2. Cài đặt dependencies:

```bash
flutter pub get
```

3. Generate code (nếu cần):

```bash
flutter pub run build_runner build
```

## 📁 Cấu trúc thư mục

```
lib/
├── config/
│   ├── app_config.dart      # Cấu hình app và base URL
│   └── api_config.dart      # Cấu hình Dio và interceptors
├── models/
│   └── example_model.dart   # Model dữ liệu
├── services/
│   └── api_service.dart     # API service để gọi backend
├── providers/
│   └── example_provider.dart # State management với Provider
├── screens/
│   ├── home_screen.dart
│   ├── example_detail_screen.dart
│   └── create_example_screen.dart
└── main.dart                # Entry point
```

## ⚙️ Cấu hình Backend URL

Base URL của backend được lưu trong file `lib/config/app_config.dart`:

```dart
static const String baseUrl = 'http://192.168.1.2:5000';
```

Để thay đổi URL backend, chỉ cần sửa const này.

**Lưu ý khi test trên emulator/device thực:**

- Android Emulator: `http://10.0.2.2:5000` hoặc IP máy tính `http://192.168.1.2:5000`
- iOS Simulator: `http://localhost:5000` hoặc IP máy tính `http://192.168.1.2:5000`
- Device thực: `http://192.168.1.2:5000` (IP máy tính chạy backend)

## 🔧 Dependencies chính

- **provider**: State management
- **dio**: HTTP client mạnh mẽ
- **http**: HTTP client cơ bản
- **shared_preferences**: Lưu dữ liệu local
- **json_annotation/json_serializable**: JSON serialization

## 📱 Chạy ứng dụng

```bash
# Development
flutter run

# Chạy trên thiết bị cụ thể
flutter run -d <device-id>
```

## 🔗 Kết nối với Backend

App đã được cấu hình sẵn để kết nối với backend tại:

- Base URL: `http://192.168.1.2:5000`
- API Base: `http://192.168.1.2:5000/api`

Các endpoints đã được định nghĩa trong `app_config.dart`.

## 📝 Tính năng

- ✅ CRUD operations với backend API
- ✅ State management với Provider
- ✅ Error handling
- ✅ Loading states
- ✅ Pull to refresh
- ✅ Validation forms
