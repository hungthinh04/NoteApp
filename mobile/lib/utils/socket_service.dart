import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../config/app_config.dart';

class SocketService {
  IO.Socket? _socket;
  Function(dynamic)? onNoteCreated;
  Function(dynamic)? onNoteUpdated;
  Function(dynamic)? onNoteDeleted;

  void connect(String userId) {
    
    _socket = IO.io(
      AppConfig.baseUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      print('✅ Socket connected');
      _socket!.emit('join', userId);
    });

    _socket!.on('note:created', (data) {
      if (onNoteCreated != null) {
        onNoteCreated!(data);
      }
    });

    _socket!.on('note:updated', (data) {
      if (onNoteUpdated != null) {
        onNoteUpdated!(data);
      }
    });

    _socket!.on('note:deleted', (data) {
      if (onNoteDeleted != null) {
        onNoteDeleted!(data);
      }
    });

    _socket!.onDisconnect((_) {
      print('❌ Socket disconnected');
    });

    _socket!.onError((error) {
      print('❌ Socket error: $error');
    });
  }

  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  bool get isConnected => _socket?.connected ?? false;
}

