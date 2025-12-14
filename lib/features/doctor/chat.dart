// ignore_for_file: library_prefixes, unnecessary_underscores, sized_box_for_whitespace, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dentalink/core/constants/api_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/services/notification_tracker_service.dart';
import 'confirmation_end.dart'; // Import the confirmation file

// --- WIDGET UTAMA HALAMAN CHAT (DOKTER) ---
class ChatScreen extends StatefulWidget {
  final int?
  doctorId; // NOTE: For doctor view, this is the PATIENT's ID that doctor is chatting with
  final String? doctorName; // NOTE: For doctor view, this is the PATIENT's name
  final String? partnerName;
  final String? partnerRole;
  final String? partnerAvatar;
  final bool? isOnline;

  const ChatScreen({
    super.key,
    this.doctorId,
    this.doctorName,
    this.partnerName,
    this.partnerRole,
    this.partnerAvatar,
    this.isOnline,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  int? _currentUserId; // Doctor's ID
  bool _isLoading = true;
  bool _isSessionEnded = false; // Track if session has ended

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Muat ulang pesan saat kembali ke layar ini
    // Jika ini adalah navigasi kembali setelah sebelumnya meninggalkan layar ini
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Tambahkan sedikit delay untuk memastikan UI sudah siap
      Future.delayed(Duration(milliseconds: 500), () {
        if (!_isSessionEnded && mounted) {
          _loadMessages();
        }
      });
    });
  }

  Future<void> _loadMessages() async {
    // Load messages dari state lokal saat kembali ke room chat
    // Kita tidak mengambil pesan dari API lagi, hanya menampilkan pesan yang sudah diterima via WebSocket
    try {
      // Jika konsultasi sudah berakhir, tidak perlu menampilkan pesan
      if (_isSessionEnded) {
        if (mounted) {
          setState(() {
            _messages = [];
          });
        }
        return;
      }

      // Ambil ID konsultasi aktif untuk memfilter pesan
      List<ConsultationModel.Consultation> activeConsultations =
          await ChatService.getActiveConsultations();
      ConsultationModel.Consultation? activeConsultation;
      for (var consultation in activeConsultations) {
        if (consultation.patient?.user?.id == widget.doctorId) {
          activeConsultation = consultation;
          break;
        }
      }

      if (mounted) {
        setState(() {
          // Gunakan pesan-pesan yang sudah ada di state, hanya filter berdasarkan konsultasi aktif
          if (activeConsultation != null) {
            // Filter pesan hanya yang sesuai dengan konsultasi aktif
            List<Message> filteredMessages = _messages.where((message) {
              // Jika pesan memiliki consultation_id, cocokkan dengan konsultasi aktif
              if (message.toJson().containsKey('consultation_id') &&
                  message.toJson()['consultation_id'] != null &&
                  activeConsultation?.consultationId != null) {
                return message.toJson()['consultation_id'] ==
                    activeConsultation!.consultationId;
              }
              // Jika pesan tidak memiliki consultation_id, tampilkan semua pesan karena mungkin dari sebelum sistem konsultasi
              return true;
            }).toList();

            _messages = ChatService.removeDuplicateMessages(filteredMessages);
          } else {
            // Jika tidak ada konsultasi aktif, tampilkan semua pesan
            _messages = ChatService.removeDuplicateMessages(_messages);
          }

          // Urutkan pesan
          _messages.sort((a, b) {
            DateTime timeA = DateTime.parse(
              a.timestamp ?? DateTime.now().toIso8601String(),
            );
            DateTime timeB = DateTime.parse(
              b.timestamp ?? DateTime.now().toIso8601String(),
            );
            return timeA.compareTo(timeB);
          });
        });
      }
    } catch (e) {
      debugPrint('Gagal memfilter pesan saat load: $e');
      if (mounted) {
        setState(() {
          // Jika terjadi error, tampilkan pesan yang ada dengan menghapus duplikat
          _messages = ChatService.removeDuplicateMessages(_messages);

          // Urutkan pesan
          _messages.sort((a, b) {
            DateTime timeA = DateTime.parse(
              a.timestamp ?? DateTime.now().toIso8601String(),
            );
            DateTime timeB = DateTime.parse(
              b.timestamp ?? DateTime.now().toIso8601String(),
            );
            return timeA.compareTo(timeB);
          });
        });
      }
    }
  }

  Future<void> _initializeChat() async {
    // Cek apakah doctorId ada - jika tidak ada, tampilkan error
    if (widget.doctorId == null) {
      debugPrint(
        'Error: doctorId (patient ID) is null, cannot start chat session',
      );
      setState(() {
        _isLoading = false;
      });
      // Tidak lanjutkan inisialisasi
      return;
    }

    // Bersihkan cache pesan WebSocket untuk user ini saat membuka chat
    ChatService.clearWebSocketMessageCache(widget.doctorId!);

    // Mendapatkan ID pengguna saat ini (dokter)
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userJson = prefs.getString('user');
    if (userJson != null) {
      final userData = json.decode(userJson);
      _currentUserId = userData['id'];
    } else {
      // Jika tidak ada info user dari 'user', coba dari auth service atau user endpoint
      // Ambil user dari API
      try {
        final token = prefs.getString('auth_token');
        if (token != null) {
          final response = await http.get(
            Uri.parse('${ApiConstants.BASE_URL}/user'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          );

          if (response.statusCode == 200) {
            final userData = json.decode(response.body)['data'];
            _currentUserId = userData['id'];
            // Simpan ke shared preferences untuk digunakan nanti
            await prefs.setString('user', json.encode(userData));
          } else {
            // Jika gagal mendapatkan user, tampilkan error
            debugPrint(
              'Gagal mendapatkan data pengguna: ${response.statusCode}',
            );
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
            }
            // Tidak lanjutkan inisialisasi jika tidak bisa mendapatkan user ID
            return;
          }
        } else {
          // Jika tidak ada token auth, tampilkan error
          debugPrint(
            'Tidak ada token auth, tidak bisa mendapatkan data pengguna',
          );
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
          }
          return;
        }
      } catch (e) {
        debugPrint('Error getting user data: $e');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }

      // Jika tetap tidak bisa mendapatkan user ID, set ke null dan tampilkan error
      if (_currentUserId == null) {
        debugPrint('Error: Tidak bisa mendapatkan ID user saat ini');
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        return;
      }
    }

    // Pastikan WebSocket terkoneksi
    try {
      await ChatService.connectWebSocket();
      debugPrint('WebSocket connected successfully for doctor');
    } catch (e) {
      debugPrint('Failed to connect WebSocket for doctor: $e');
    }

    // Buka sesi chat dengan pasien (widget.doctorId sebenarnya adalah ID pasien)
    try {
      await ChatService.openChatSession(
        widget.doctorId!,
        widget.doctorName ?? 'Unknown',
      );
      debugPrint('Chat session opened with patient ID: ${widget.doctorId}');
    } catch (e) {
      debugPrint('Failed to open chat session: $e');
    }

    // Buka sesi konsultasi aktif dengan pasien
    try {
      // Ambil ID konsultasi aktif dari backend
      List<ConsultationModel.Consultation> activeConsultations =
          await ChatService.getActiveConsultations();
      ConsultationModel.Consultation? activeConsultation;
      for (var consultation in activeConsultations) {
        if (consultation.patient?.user?.id == widget.doctorId) {
          activeConsultation = consultation;
          break;
        }
      }

      if (activeConsultation != null &&
          activeConsultation.consultationId != null) {
        // Buka sesi konsultasi aktif
        await ConsultationSessionService.openConsultationSession(
          activeConsultation.consultationId!,
          widget.doctorId!,
          widget.doctorName ?? 'Unknown',
        );
        debugPrint(
          'Consultation session opened with consultation ID: ${activeConsultation.consultationId}',
        );

        // Hanya ambil pesan dari konsultasi aktif ini
        // Mendapatkan riwayat pesan hanya dari konsultasi aktif
        try {
          // Gunakan endpoint yang spesifik untuk konsultasi aktif
          final messages = await ChatService.getActiveConsultationMessages(
            widget.doctorId!,
          ); // widget.doctorId adalah ID pasien

          // Ambil juga pesan lokal untuk konsultasi aktif ini
          final localMessages = await ChatService.getLocalMessages(
            widget.doctorId!,
          );

          // Gabungkan pesan dari API dan lokal, lalu urutkan
          List<Message> combinedMessages = [...messages, ...localMessages];

          // Filter pesan hanya yang memiliki consultation_id yang cocok dengan konsultasi aktif saat ini
          int activeConsultationId = activeConsultation.consultationId!;
          combinedMessages = combinedMessages.where((message) {
            // Tampilkan pesan hanya jika memiliki consultation_id yang cocok
            // atau jika tidak memiliki consultation_id tapi kita tetap ingin menampilkannya
            if (message.toJson().containsKey('consultation_id') &&
                message.toJson()['consultation_id'] != null) {
              // Jika pesan memiliki consultation_id, hanya tampilkan jika cocok
              return message.toJson()['consultation_id'] ==
                  activeConsultationId;
            } else {
              // Jika pesan tidak memiliki consultation_id, kita abaikan untuk mencegah pesan lama muncul
              return false;
            }
          }).toList();

          combinedMessages.sort((a, b) {
            DateTime timeA = DateTime.parse(
              a.timestamp ?? DateTime.now().toIso8601String(),
            );
            DateTime timeB = DateTime.parse(
              b.timestamp ?? DateTime.now().toIso8601String(),
            );
            return timeA.compareTo(timeB);
          });

          setState(() {
            _messages = combinedMessages;
            _isLoading = false;
          });
        } catch (e) {
          debugPrint('Gagal memuat pesan dari konsultasi aktif: $e');
          // Fallback ke endpoint umum jika endpoint aktif gagal
          try {
            final messages = await ChatService.getMessages(
              widget.doctorId!,
            ); // widget.doctorId adalah ID pasien
            setState(() {
              _messages = messages;
              _isLoading = false;
            });
          } catch (fallbackError) {
            debugPrint('Fallback juga gagal: $fallbackError');
            setState(() {
              _isLoading = false;
            });
          }
        }
      } else {
        // Tidak ada konsultasi aktif, berarti ini adalah awal dari sesi baru
        debugPrint(
          'No active consultation found with patient ID: ${widget.doctorId}, starting fresh session',
        );
        setState(() {
          _messages = []; // Kosongkan pesan karena tidak ada konsultasi aktif
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Failed to open consultation session: $e');
      setState(() {
        _isLoading = false;
      });
    }

    // Mendengarkan pesan real-time dengan pendekatan listener
    ChatService.addMessageListener(_handleNewMessage);

    // Tambahkan listener untuk update status konsultasi (termasuk penutupan konsultasi)
    ChatService.addStatusUpdateListener(_handleStatusUpdate);

    // Muat riwayat pesan dari API SEKALI SAJA saat inisialisasi
    // untuk memberikan konteks pesan sebelumnya
    try {
      // Ambil ID konsultasi aktif
      List<ConsultationModel.Consultation> activeConsultations =
          await ChatService.getActiveConsultations();
      ConsultationModel.Consultation? activeConsultation;
      for (var consultation in activeConsultations) {
        if (consultation.patient?.user?.id == widget.doctorId) {
          activeConsultation = consultation;
          break;
        }
      }

      List<Message> initialMessages = [];
      if (activeConsultation != null &&
          activeConsultation.consultationId != null) {
        // Ambil pesan berdasarkan consultation_id
        initialMessages = await ChatService.getMessagesByConsultation(
          activeConsultation.consultationId!,
        );
      } else {
        // Jika tidak ada konsultasi aktif, ambil pesan umum
        initialMessages = await ChatService.getMessages(widget.doctorId!);
      }

      // Filter dan urutkan pesan
      initialMessages = ChatService.removeDuplicateMessages(initialMessages);
      initialMessages.sort((a, b) {
        DateTime timeA = DateTime.parse(
          a.timestamp ?? DateTime.now().toIso8601String(),
        );
        DateTime timeB = DateTime.parse(
          b.timestamp ?? DateTime.now().toIso8601String(),
        );
        return timeA.compareTo(timeB);
      });

      if (mounted) {
        setState(() {
          _messages = initialMessages;
        });
      }
    } catch (e) {
      debugPrint('Gagal memuat riwayat pesan awal: $e');
      // Tetap lanjutkan dan gunakan _loadMessages untuk menampilkan pesan kosong jika perlu
    }

    // Mark messages as read when chat is opened
    if (widget.doctorId != null) {
      ChatService.markMessagesAsReadForUser(widget.doctorId!);
    }

    // Update unread message count in notification tracker
    if (widget.doctorId != null) {
      // Clear any unread notifications for this user
      NotificationTrackerService().markAsRead(widget.doctorId!);
    }
  }

  void _handleNewMessage(Map<String, dynamic> messageData) async {
    try {
      final senderId = messageData['sender_id'];
      final receiverId = messageData['receiver_id'];
      final content = messageData['message'];
      final type = messageData['type'] ?? 'text';
      final timestampStr = messageData['timestamp'];
      // Pastikan _currentUserId sudah diinisialisasi
      if (_currentUserId == null) {
        debugPrint('_currentUserId belum diinisialisasi');
        return;
      }

      // Hanya proses pesan jika itu dari pasien yang sedang diajak chat (dan bukan dari pengguna saat ini)
      // Atau pesan dikirim ke pengguna saat ini (tapi dari pasien)
      final isFromPatient =
          widget.doctorId != null && senderId == widget.doctorId;
      final isToCurrentUser = receiverId == _currentUserId;

      if (isFromPatient && isToCurrentUser) {
        // Ambil konsultasi aktif saat ini
        List<ConsultationModel.Consultation> activeConsultations =
            await ChatService.getActiveConsultations();
        ConsultationModel.Consultation? activeConsultation;
        for (var consultation in activeConsultations) {
          if (consultation.patient?.user?.id == widget.doctorId) {
            activeConsultation = consultation;
            break;
          }
        }

        // Periksa apakah pesan ini sesuai dengan konsultasi aktif
        bool isFromActiveConsultation =
            true; // Default asumsi ya, cek jika ada consultation_id

        if (messageData.containsKey('consultation_id') &&
            messageData['consultation_id'] != null &&
            activeConsultation != null &&
            activeConsultation.consultationId != null) {
          isFromActiveConsultation =
              messageData['consultation_id'] ==
              activeConsultation.consultationId;
        }

        if (!isFromActiveConsultation) {
          // Jika pesan tidak dari konsultasi aktif, abaikan
          return;
        }

        // Buat pesan baru dari data yang diterima
        final receivedMessage = Message(
          id: messageData['id'],
          senderId: senderId,
          receiverId: receiverId,
          message: content,
          type: type, // Gunakan type dari data
          timestamp: timestampStr,
          isRead: messageData['is_read'],
          senderName:
              messageData['sender_name'] ??
              messageData['sender_username'] ??
              'Unknown',
          isReceived: true, // Penting: tandai bahwa ini pesan diterima
          status: 'received', // Tandai status sebagai diterima
        );

        // Tambahkan langsung ke state tanpa pengecekan duplikat untuk sekarang
        if (mounted && !_isSessionEnded) {
          setState(() {
            _messages.add(receivedMessage);
          });
        }
      } else if (senderId == _currentUserId && receiverId == widget.doctorId) {
        // Ini adalah pesan yang dikirim dari dokter ke pasien dan di-echo oleh server WebSocket
        // Di sini kita bisa memperbarui status pesan lokal yang sudah dikirim sebelumnya
        final sentMessageId = messageData['id'];
        if (sentMessageId != null) {
          // Pastikan ID pesan tidak null
          final messageIndex = _messages.indexWhere(
            (msg) =>
                msg.senderId == _currentUserId &&
                msg.receiverId == widget.doctorId &&
                msg.message == content &&
                msg.status !=
                    'sent', // Hanya update jika belum dalam status 'sent'
          );

          if (messageIndex != -1 && mounted && !_isSessionEnded) {
            setState(() {
              _messages[messageIndex] = _messages[messageIndex].copyWith(
                id: sentMessageId,
                status: 'sent', // Perbarui status menjadi 'sent'
              );
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error handling received message: $e');
    }
  }

  // Handle status update notifications (including consultation end)
  void _handleStatusUpdate(Map<String, dynamic> statusData) {
    debugPrint('Menerima status update di dokter: $statusData');

    // Cek apakah ini adalah notifikasi konsultasi diakhiri
    String? action = statusData['action'];
    String? eventType = statusData['event'] ?? statusData['type'] ?? '';

    if (action != null && action == 'consultation_ended' ||
        eventType == 'consultation_ended') {
      // Ini adalah notifikasi bahwa konsultasi telah diakhiri oleh pasien atau dokter
      setState(() {
        _isSessionEnded = true;
      });

      // Bersihkan daftar pesan karena konsultasi telah diakhiri
      if (mounted) {
        setState(() {
          _messages.clear();
        });
      }

      // Tampilkan notifikasi bahwa konsultasi telah diakhiri
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(statusData['message'] ?? 'Konsultasi telah diakhiri'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    // Hapus listener saat screen di dispose
    ChatService.removeMessageListener(_handleNewMessage);
    ChatService.removeStatusUpdateListener(_handleStatusUpdate);
    _textController.dispose();
    _scrollController.dispose();

    // Jangan putuskan koneksi WebSocket saat pindah screen
    // Koneksi WebSocket akan putus saat logout atau aplikasi benar-benar ditutup
    // ChatService.disconnect();

    // Tutup sesi chat saat screen dispose
    ChatService.closeChatSession();

    super.dispose();
  }

  // Fungsi untuk menangani pengiriman pesan - sekarang hanya fokus ke WebSocket
  Future<void> _handleSendMessage() async {
    // Cek apakah konsultasi sudah diakhiri
    if (_isSessionEnded) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sesi konsultasi telah diakhiri'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (_textController.text.trim().isEmpty ||
        widget.doctorId == null ||
        _currentUserId == null) {
      return;
    }

    final text = _textController.text.trim();
    _textController.clear();

    // Buat pesan lokal untuk ditampilkan di UI sementara
    final localMessage = Message(
      senderId: _currentUserId, // Dokter mengirim pesan
      receiverId: widget
          .doctorId, // Ke pasien (widget.doctorId sebenarnya adalah ID pasien saat ini)
      message: text,
      type: 'text',
      timestamp: DateTime.now().toIso8601String(),
      isRead: false,
      status: 'sending', // Tandai sedang dikirim
    );

    // Tambahkan ke list dan tampilkan di UI
    if (mounted && !_isSessionEnded) {
      setState(() {
        _messages.add(localMessage);
      });
    }

    // Scroll ke pesan terbaru
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    // Kirim pesan melalui WebSocket untuk real-time delivery dan penyimpanan ke database
    try {
      // Kirim melalui WebSocket untuk real-time delivery
      // Socket.IO server akan menyimpan pesan ke database
      if (ChatService.isConnected && widget.doctorId != null) {
        ChatService.sendRealTimeMessage(
          _currentUserId,
          widget.doctorId,
          text,
          'text',
        );

        // Update status pesan setelah dikirim melalui WebSocket
        final index = _messages.indexWhere(
          (msg) =>
              msg.senderId == localMessage.senderId &&
              msg.timestamp == localMessage.timestamp &&
              msg.message == localMessage.message,
        );
        if (index != -1 && mounted) {
          setState(() {
            _messages[index] = localMessage.copyWith(status: 'sent');
          });
        }
      } else {
        // Simpan sebagai offline message jika WebSocket tidak terhubung
        if (widget.doctorId != null) {
          await ChatService.saveOfflineMessage(
            widget.doctorId!,
            localMessage.copyWith(status: 'offline'),
          );
          if (mounted) {
            setState(() {
              _messages[_messages.length - 1] = localMessage.copyWith(
                status: 'offline',
              );
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Gagal mengirim pesan via WebSocket: $e');

      // Simpan sebagai offline message jika ada error
      if (widget.doctorId != null) {
        await ChatService.saveOfflineMessage(
          widget.doctorId!,
          localMessage.copyWith(status: 'offline'),
        );
        if (mounted) {
          setState(() {
            _messages[_messages.length - 1] = localMessage.copyWith(
              status: 'offline',
            );
          });
        }
      }
    }
  }

  // Fungsi untuk menangani perubahan teks (mengetik)
  void _handleTextChange(String text) {
    // Typing indicators not implemented in server yet
  }

  // --- FUNGSI AKHIRI SESI ---
  void _endSession() async {
    if (widget.doctorId != null) {
      try {
        // Cari consultation_id berdasarkan pasien ini
        // Dalam implementasi nyata, Anda mungkin ingin menyimpan consultation_id di state
        // Untuk sekarang, kita asumsikan kita mencari pasien yang sedang aktif

        // Ambil semua konsultasi aktif
        List<ConsultationModel.Consultation> activeConsultations =
            await ChatService.getActiveConsultations();

        // Cari konsultasi yang terkait dengan pasien ini
        ConsultationModel.Consultation? targetConsultation;
        for (var consultation in activeConsultations) {
          if (consultation.patient?.user?.id == widget.doctorId) {
            targetConsultation = consultation;
            break;
          }
        }

        if (targetConsultation != null &&
            targetConsultation.consultationId != null) {
          // Akhiri konsultasi di backend
          await ChatService.endConsultation(targetConsultation.consultationId!);
        } else {
          // Jika tidak ditemukan konsultasi aktif, buat konsultasi baru lalu akhiri
          // Ini untuk kasus dimana dokter dan pasien sudah berkomunikasi tapi belum ada entry di consultations
          ConsultationModel.Consultation consultation =
              await ChatService.startConsultation(widget.doctorId!);
          if (consultation.consultationId != null) {
            await ChatService.endConsultation(consultation.consultationId!);
          }
        }
      } catch (e) {
        debugPrint('Gagal mengakhiri konsultasi: $e');
      }
    }

    setState(() {
      _isSessionEnded = true;
      _messages.clear(); // Bersihkan daftar pesan setelah sesi diakhiri
    });

    // Tutup sesi konsultasi aktif
    await ConsultationSessionService.closeConsultationSession();

    // Bersihkan pesan lokal untuk membuat sesi baru yang benar-benar bersih
    if (widget.doctorId != null) {
      await ChatService.clearLocalMessagesForUser(widget.doctorId!);
    }

    // Tambahkan konsultasi ini ke daftar konsultasi yang telah ditutup
    List<ConsultationModel.Consultation> activeConsultations =
        await ChatService.getActiveConsultations();
    ConsultationModel.Consultation? activeConsultation;
    for (var consultation in activeConsultations) {
      if (consultation.patient?.user?.id == widget.doctorId) {
        activeConsultation = consultation;
        break;
      }
    }

    if (activeConsultation != null) {
      await ConsultationSessionService.addEndedConsultation(
        activeConsultation.consultationId!,
      );
    }

    // Juga tutup sesi chat biasa
    ChatService.closeChatSession();

    // Tampilkan dialog notifikasi bahwa sesi telah diakhiri
    _showSessionEndedDialog(context);
  }

  // Fungsi untuk menampilkan dialog setelah sesi diakhiri
  void _showSessionEndedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sesi Berhasil Diakhiri'),
          content: const Text(
            'Anda telah mengakhiri sesi konsultasi. Apakah Anda ingin kembali ke halaman konsultasi?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
              },
              child: const Text('Nanti Saja'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Tutup dialog
                Navigator.pop(
                  context,
                ); // Kembali ke halaman sebelumnya (halaman konsultasi)
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF3B30),
                foregroundColor: Colors.white,
              ),
              child: const Text('Kembali'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Tampilkan error screen jika doctorId null
    if (widget.doctorId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat Error')),
        body: const Center(
          child: Text(
            'Tidak dapat membuka layar chat: Informasi pasien tidak lengkap',
          ),
        ),
      );
    }

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F6F6),
        appBar: _buildCustomAppBar(),
        body: Column(
          children: [
            // 1. Area List Chat
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : Stack(
                      children: [
                        ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(10.0),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            // Cek apakah pesan ini dari dokter saat ini atau bukan
                            // Karena pesan dari WebSocket selalu dari lawan bicara,
                            // maka jika pesan memiliki isReceived: true, itu pasti bukan dari kita
                            final isFromCurrentDoctor =
                                message.senderId == _currentUserId;
                            final isReceivedViaWebSocket =
                                message.isReceived == true;

                            // Jika pesan diterima dari WebSocket, itu berarti dari lawan bicara (pasien)
                            final isMe = isReceivedViaWebSocket
                                ? false
                                : isFromCurrentDoctor;

                            return ChatBubble(
                              key: ValueKey(
                                _messages[index],
                              ), // Tambahkan key untuk performa
                              text: message.message ?? '',
                              time: message.timestamp ?? '',
                              isMe: isMe,
                              isSeen: message.isRead ?? false,
                              type: message
                                  .type, // Pass message type to handle images properly
                            );
                          },
                        ),
                        // --- BANNER NOTIFIKASI SESI BERAKHIR ---
                        ..._isSessionEnded
                            ? [
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 16,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: Color(
                                        0xFFFF3B30,
                                      ), // Warna Merah Background
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        // --- ICON STACK (PUTIH, TANPA ROTASI) ---
                                        SizedBox(
                                          width: 30,
                                          height: 30,
                                          child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              // 1. Icon Send (Belakang)
                                              const Icon(
                                                Icons.send,
                                                size: 24,
                                                color: Colors.white, // Putih
                                              ),
                                              // 2. Icon Silang (Depan)
                                              Positioned(
                                                right: 0,
                                                bottom: 0,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: const Color(
                                                      0xFFFF3B30,
                                                    ), // Samakan dengan background banner
                                                    shape: BoxShape.circle,
                                                    // Border merah tebal agar terlihat "memotong" icon send
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFFFF3B30,
                                                      ),
                                                      width: 2.0,
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.cancel,
                                                    size: 12,
                                                    color:
                                                        Colors.white, // Putih
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // ----------------------------------------
                                        const SizedBox(width: 8),

                                        Text(
                                          "Anda Telah Mengakhiri Sesi Konsultasi Ini",
                                          style: GoogleFonts.instrumentSans(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ]
                            : [],
                      ],
                    ),
            ),

            // Area Input (Disabled jika sesi berakhir, opsional)
            _buildInputArea(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildCustomAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      toolbarHeight: 70,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFF555555), size: 24),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.grey,
                backgroundImage:
                    (widget.partnerAvatar != null &&
                        widget.partnerAvatar!.isNotEmpty)
                    ? AssetImage(widget.partnerAvatar!)
                    : null,
                onBackgroundImageError:
                    (widget.partnerAvatar != null &&
                        widget.partnerAvatar!.isNotEmpty)
                    ? (_, __) {}
                    : null,
                child:
                    (widget.partnerAvatar == null ||
                        widget.partnerAvatar!.isEmpty)
                    ? const Icon(Icons.person, color: Colors.white)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: (widget.isOnline ?? false) == true
                        ? Colors.green
                        : Colors.grey,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            // Gunakan Expanded agar teks tidak menabrak tombol
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.partnerName ?? widget.doctorName ?? 'Pasien',
                  style: const TextStyle(
                    color: Color(0xFF1A237E),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  widget.partnerRole ?? 'Pasien',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        // --- TOMBOL AKHIRI SESI ---
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: SizedBox(
              height: 32,
              child: ElevatedButton(
                onPressed: _isSessionEnded
                    ? null // Disabled jika sudah berakhir
                    : () {
                        // Panggil Popup Konfirmasi dari file confirmation_end.dart
                        showEndSessionConfirmation(context, _endSession);
                      },
                style: ElevatedButton.styleFrom(
                  // Warna Merah jika aktif, Abu-abu jika nonaktif
                  backgroundColor: _isSessionEnded
                      ? Colors.grey
                      : const Color(0xFFFF3B30),
                  disabledBackgroundColor: Colors.grey.shade400,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  elevation: 0,
                ),
                child: Text(
                  'Akhiri',
                  style: GoogleFonts.instrumentSans(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(height: 1.0, color: Colors.grey[300]),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _isSessionEnded
                    ? Colors.grey[200]
                    : Colors.grey[100], // Change background when session ends
                borderRadius: BorderRadius.circular(30.0),
                border: Border.all(color: Colors.black, width: 1.0),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller:
                          _textController, // 2. PASTIKAN CONTROLLER TERHUBUNG
                      onChanged: _isSessionEnded
                          ? null
                          : _handleTextChange, // Disable listener when session ends
                      enabled:
                          !_isSessionEnded, // Disable input jika sesi berakhir
                      decoration: InputDecoration(
                        hintText: _isSessionEnded
                            ? "Sesi berakhir"
                            : "Tulis pesan",
                        hintStyle: TextStyle(
                          color: Colors.grey,
                          fontFamily: 'InstrumentSans',
                        ), // Use consistent font
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                      // Opsional: Kirim pesan saat menekan Enter/Done di keyboard
                      onSubmitted: (_) =>
                          _isSessionEnded ? null : _handleSendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.medical_services,
                      color: _isSessionEnded ? Colors.grey : Colors.grey[600],
                    ),
                    onPressed: _isSessionEnded
                        ? null
                        : () {
                            _showAksiDokterPopup(context);
                          },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8.0),
          // Tombol Kirim
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _isSessionEnded ? Colors.grey : const Color(0xFF2158A1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: _isSessionEnded
                  ? null
                  : _handleSendMessage, // <-- Ini memanggil fungsi kirim
            ),
          ),
        ],
      ),
    );
  }

  void _showAksiDokterPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.medical_services),
                title: const Text('Buat Resep'),
                onTap: () {
                  Navigator.pop(context);
                  // Navigasi ke halaman pembuatan resep
                  // Kita hanya menampilkan pesan karena ResepScreen mungkin belum diimplementasikan
                  // atau tidak ditemukan di project ini
                  if (widget.doctorId != null) {
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => ResepScreen(patientId: widget.doctorId),
                    //   ),
                    // );
                    // Sementara menampilkan snackbar untuk menunjukkan bahwa fitur ini akan datang
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fitur pembuatan resep akan segera hadir',
                        ),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }
                },
              ),
              // Tambahkan opsi lain jika diperlukan
            ],
          ),
        );
      },
    );
  }
}

class ChatBubble extends StatelessWidget {
  final String text;
  final String time;
  final bool isMe;
  final bool isSeen;
  final String? type; // Add type parameter to handle different message types

  const ChatBubble({
    super.key,
    required this.text,
    required this.time,
    required this.isMe,
    this.isSeen = false,
    this.type, // Add type parameter
  });

  @override
  Widget build(BuildContext context) {
    DateTime timestamp;
    try {
      timestamp = time.isNotEmpty ? DateTime.parse(time) : DateTime.now();
    } catch (_) {
      timestamp = DateTime.now();
    }

    final timeString =
        "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFC3E7FD) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: isMe
                ? const Radius.circular(20)
                : const Radius.circular(0),
            bottomRight: isMe
                ? const Radius.circular(0)
                : const Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (type == 'image')
              // Display image if message type is image
              Container(
                constraints: BoxConstraints(
                  maxWidth: 200, // Max width of image
                  maxHeight: 200, // Max height of image
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    text, // URL of the image is in text field
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 100,
                        height: 100,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                        ),
                      );
                    },
                  ),
                ),
              )
            else
              // Display text if message type is not image
              Padding(
                padding: const EdgeInsets.only(left: 12, right: 8, top: 8),
                child: Text(
                  text,
                  style: const TextStyle(color: Colors.black87, fontSize: 15),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4, top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeString,
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                  if (isMe) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all, size: 14, color: Colors.blue),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
