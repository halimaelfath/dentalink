import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as socket_io;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/models/message.dart';
import 'dart:convert';
import 'package:dentalink/core/utils/server_config.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'package:dentalink/core/services/notification_tracker_service.dart';

class WebSocketService {
  static socket_io.Socket? _socket;
  static bool _isConnected = false;
  static final List<Function(Map<String, dynamic>)> _messageListeners = [];
  static final List<Function(Map<String, dynamic>)> _statusUpdateListeners = [];
  static StreamController<Message>? _messageStreamController;
  static Stream<Message>? _messageStream;

  // Inisialisasi koneksi WebSocket
  static Future<void> initialize() async {
    _messageStreamController = StreamController<Message>.broadcast();
    _messageStream = _messageStreamController!.stream;

    // Tidak melakukan koneksi langsung di sini karena perlu token setelah login
  }

  // Inisialisasi koneksi WebSocket
  static Future<void> connect() async {
    if (_isConnected) {
      debugPrint('WebSocket already connected');
      return;
    }

    // Ambil token dari shared preferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token =
        prefs.getString('access_token') ?? prefs.getString('auth_token');

    if (token == null) {
      debugPrint('No token found, cannot connect to WebSocket');
      return;
    }

    try {
      // Connect ke WebSocket server
      String websocketUrl =
          ServerConfig.websocketUrl; // Gunakan URL dari ServerConfig

      _socket = socket_io.io(
        websocketUrl,
        socket_io.OptionBuilder()
            .setTransports([
              'websocket',
              'polling',
            ]) // Gunakan websocket dan polling sebagai fallback
            .enableAutoConnect()
            .enableReconnection()
            .setTimeout(20000) // Set timeout 20 detik
            .setQuery({'token': token}) // Kirim token untuk otentikasi
            .build(),
      );

      _socket!.onConnect((data) {
        debugPrint('Connected to WebSocket server');
        _isConnected = true;

        // Kirim pesan offline yang tertunda
        _sendOfflineMessages();
      });

      _socket!.onDisconnect((data) {
        debugPrint('Disconnected from WebSocket server: $data');
        _isConnected = false;
      });

      _socket!.onConnectError((data) {
        debugPrint('Connection error: $data');
        _isConnected = false;
      });

      _socket!.on('connect_error', (data) {
        debugPrint('Detailed connection error: $data');
        _isConnected = false;
      });

      _socket!.on('message_received', (data) {
        debugPrint('Message received: $data');

        // Check if this is an incoming message (not sent by current user)
        // Using Future.microtask to handle async operation
        Future.microtask(() async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          String? userJson = prefs.getString('user');
          int? currentUserId;

          if (userJson != null) {
            final userData = json.decode(userJson);
            currentUserId = userData['id'] ?? userData['user_id'];
          }

          int? senderId = data['sender_id'];

          // If this is an incoming message from another user, increment unread count
          if (senderId != null &&
              currentUserId != null &&
              senderId != currentUserId) {
            NotificationTrackerService().addUnreadMessage(senderId);
          }
        });

        // Panggil semua listener dengan data pesan
        for (var listener in _messageListeners) {
          listener(data);
        }

        // Tambahkan pesan ke stream untuk listener
        try {
          Message message = Message.fromJson(data);
          if (_messageStreamController != null &&
              !_messageStreamController!.isClosed) {
            _messageStreamController!.add(message);
          }
        } catch (e) {
          debugPrint('Error parsing received message: $e');
          // Coba parsing manual jika struktur data berbeda
          try {
            // Buat pesan dengan struktur yang diterima dari websocket
            Message message = Message(
              id: data['id'],
              senderId: data['sender_id'],
              receiverId: data['receiver_id'],
              message: data['message'],
              type: data['type'] ?? 'text',
              timestamp: data['timestamp'],
              isRead: data['is_read'] ?? false,
              senderName:
                  data['sender_name'] ?? data['sender_username'] ?? 'Unknown',
              isReceived: true,
              status: 'received',
            );
            if (_messageStreamController != null &&
                !_messageStreamController!.isClosed) {
              _messageStreamController!.add(message);
            }
          } catch (parseError) {
            debugPrint('Error creating message manually: $parseError');
          }
        }
      });

      // Tambahkan listener untuk status update
      _socket!.on('status_update', (data) {
        debugPrint('Status update received: $data');
        // Panggil semua listener status update jika ada
        // Misalnya listener untuk update status dokter di sisi pasien
        for (var listener in _statusUpdateListeners) {
          listener(data);
        }
      });

      // Tambahkan listener untuk notifikasi penutupan konsultasi
      _socket!.on('consultation_ended', (data) {
        debugPrint('Consultation ended notification received: $data');
        // Panggil semua listener status update untuk notifikasi ini juga
        // Karena notifikasi ini mirip dengan status update
        for (var listener in _statusUpdateListeners) {
          listener(data);
        }
      });
    } catch (e) {
      debugPrint('WebSocket connection error: $e');
      _isConnected = false;
    }
  }

  // Subscribe ke private channel pengguna
  static void subscribeToUserChannel(int userId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('subscribe', {'channel': 'chat.$userId'});
    }
  }

  // Kirim pesan ke pengguna lain
  static void sendMessage(
    int? senderId,
    int? receiverId,
    String message,
    String type,
  ) {
    if (_socket != null && _isConnected) {
      _socket!.emit('send_message', {
        'sender_id': senderId, // Tambahkan sender_id untuk kejelasan
        'receiver_id': receiverId,
        'message': message,
        'type': type,
      });
    }
  }

  // Kirim update status ke semua pengguna
  static void sendStatusUpdate(int userId, String userName, bool isOnline) {
    if (_socket != null && _isConnected) {
      _socket!.emit('status_update', {
        'user_id': userId,
        'user_name': userName,
        'is_online': isOnline,
      });
    }
  }

  // Cek koneksi
  static bool isConnected() {
    return _isConnected;
  }

  // Disconnect dari WebSocket
  static void disconnect() {
    if (_socket != null) {
      _socket!.disconnect();
      _isConnected = false;
    }
  }

  // Hanya tutup stream controller saat aplikasi benar-benar ditutup
  static void dispose() {
    if (_socket != null) {
      _socket!.disconnect();
      _isConnected = false;
    }

    if (_messageStreamController != null &&
        !_messageStreamController!.isClosed) {
      _messageStreamController!.close();
    }
  }

  // Method untuk join chat room
  static void joinChatRoom(String roomId) {
    // Tidak diperlukan karena koneksi otomatis ke channel pengguna
  }

  // Method untuk leave chat room
  static void leaveChatRoom(String roomId) {
    // Tidak diperlukan karena koneksi otomatis
  }

  // Method untuk menandakan sedang mengetik
  static void startTyping(int? receiverId) {
    // Fungsi untuk mengetik bisa ditambahkan nanti
  }

  // Method untuk menandakan selesai mengetik
  static void stopTyping(int? receiverId) {
    // Fungsi untuk mengetik bisa ditambahkan nanti
  }

  // Getter untuk message stream
  static Stream<Message> get messageStream => _messageStream!;

  // Fungsi untuk menambahkan listener pesan
  static void addMessageListener(Function(Map<String, dynamic>) listener) {
    _messageListeners.add(listener);
  }

  // Fungsi untuk menghapus listener pesan
  static void removeMessageListener(Function(Map<String, dynamic>) listener) {
    _messageListeners.remove(listener);
  }

  // Fungsi untuk menambahkan listener status update
  static void addStatusUpdateListener(Function(Map<String, dynamic>) listener) {
    _statusUpdateListeners.add(listener);
  }

  // Fungsi untuk menghapus listener status update
  static void removeStatusUpdateListener(
    Function(Map<String, dynamic>) listener,
  ) {
    _statusUpdateListeners.remove(listener);
  }

  // Kirim pesan offline yang tertunda
  static Future<void> _sendOfflineMessages() async {
    // Panggil fungsi dari ChatService untuk mengirim pesan offline
    ChatService.sendOfflineMessages();
  }
}
