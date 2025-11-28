import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/models/user.dart';
import 'package:dentalink/core/services/websocket_service.dart';
import 'package:dentalink/core/services/message_service.dart';
import 'package:dentalink/core/services/notification_service.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  // Inisialisasi layanan-layanan
  static Future<void> initialize() async {
    await WebSocketService.initialize();
    await NotificationService.initialize();
  }

  // Method untuk mendapatkan pesan
  static Future<List<Message>> getMessages(int userId) async {
    return await MessageService.getMessages(userId);
  }

  // Method untuk mendapatkan kontak
  static Future<List<User>> getContacts() async {
    return await MessageService.getContacts();
  }

  // Method untuk mendapatkan dokter
  static Future<List<User>> getDoctors() async {
    return await MessageService.getDoctors();
  }

  // Method untuk mencari pengguna
  static Future<List<User>> searchUsers(String query) async {
    return await MessageService.searchUsers(query);
  }

  // Method untuk mengirim pesan
  static Future<Message> sendMessage(int receiverId, String message, String type) async {
    // Kirim ke server
    Message serverMessage = await MessageService.sendMessage(receiverId, message, type);
    
    // Kirim melalui WebSocket untuk real-time
    WebSocketService.sendMessage(serverMessage.senderId, serverMessage.receiverId, serverMessage.message!, serverMessage.type!);
    
    return serverMessage;
  }

  // Method untuk menandai pesan sebagai dibaca
  static Future<void> markAsRead(int userId) async {
    await MessageService.markAsRead(userId);
  }

  // Stream untuk pesan real-time dari WebSocket
  static Stream<Message> get messageStream => WebSocketService.messageStream;

  // Method untuk berhenti dari WebSocket
  static void disconnect() {
    WebSocketService.disconnect();
  }

  // Method untuk bergabung ke room chat
  static void joinChatRoom(String roomId) {
    WebSocketService.joinChatRoom(roomId);
  }

  // Method untuk meninggalkan room chat
  static void leaveChatRoom(String roomId) {
    WebSocketService.leaveChatRoom(roomId);
  }

  // Method untuk menandakan sedang mengetik
  static void startTyping(int? receiverId) {
    WebSocketService.startTyping(receiverId);
  }

  // Method untuk menandakan selesai mengetik
  static void stopTyping(int? receiverId) {
    WebSocketService.stopTyping(receiverId);
  }

  // Getter untuk koneksi WebSocket
  static bool get isConnected => WebSocketService.isConnected;
}