import 'dart:async';
import 'dart:convert';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';

class WebSocketService {
  static IO.Socket? _socket;
  static String? _authToken;
  static StreamController<Message>? _messageStreamController;
  static Stream<Message>? _messageStream;
  
  static Future<void> initialize() async {
    _messageStreamController = StreamController<Message>.broadcast();
    _messageStream = _messageStreamController!.stream;

    SharedPreferences prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('access_token');

    _connect();
  }
  
  static void _connect() {
    if (_authToken == null) {
      print('No auth token available');
      return;
    }
    
    _socket = IO.io(
      'http://localhost:6001', // Ganti dengan URL server socket.io Anda
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNewConnection()
          .setExtraHeaders({'Authorization': 'Bearer $_authToken'})
          .build(),
    );
    
    _socket!.onConnect((data) {
      print('Connected to WebSocket server');
    });
    
    _socket!.onDisconnect((data) {
      print('Disconnected from WebSocket server');
    });
    
    _socket!.on('receive_message', (data) {
      if (_messageStreamController != null && _messageStreamController!.isClosed == false) {
        Message message = Message.fromJson(data);
        _messageStreamController!.add(message);
      }
    });
    
    _socket!.on('user_typing', (data) {
      // Handle typing indicator
    });
    
    _socket!.on('user_stop_typing', (data) {
      // Handle stop typing indicator
    });
  }
  
  static void sendMessage(int? senderId, int? receiverId, String message, String type) {
    if (_socket != null && _socket!.connected) {
      final payload = {
        'sender_id': senderId,
        'receiver_id': receiverId,
        'message': message,
        'type': type,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      _socket!.emit('send_message', payload);
    } else {
      print('Socket not connected');
    }
  }
  
  static Stream<Message> get messageStream {
    return _messageStream!;
  }
  
  static void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _socket = null;
    }
    
    if (_messageStreamController != null) {
      _messageStreamController!.close();
      _messageStreamController = null;
    }
  }
  
  static void joinChatRoom(String roomId) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('join_room', {'room_id': roomId});
    }
  }
  
  static void leaveChatRoom(String roomId) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('leave_room', {'room_id': roomId});
    }
  }
  
  static void startTyping(int? receiverId) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('start_typing', {
        'sender_id': getCurrentUserId(),
        'receiver_id': receiverId
      });
    }
  }
  
  static void stopTyping(int? receiverId) {
    if (_socket != null && _socket!.connected) {
      _socket!.emit('stop_typing', {
        'sender_id': getCurrentUserId(),
        'receiver_id': receiverId
      });
    }
  }
  
  static int? getCurrentUserId() {
    // Implementasi sesuai dengan autentikasi Anda
    return null;
  }
  
  static bool get isConnected {
    return _socket != null && _socket!.connected;
  }
}