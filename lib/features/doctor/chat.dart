// ignore_for_file: library_prefixes, unnecessary_underscores, sized_box_for_whitespace, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:dentalink/core/models/message.dart';
import 'package:dentalink/core/services/chat_service.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dentalink/core/services/consultation_session_service.dart';
import 'package:dentalink/core/models/consultation.dart' as ConsultationModel;
import 'package:dentalink/core/services/notification_tracker_service.dart';
import 'confirmation_end.dart'; // Import the confirmation file
import 'resep.dart'; // Import PrescriptionScreen

// --- WIDGET UTAMA HALAMAN CHAT (DOKTER) ---
class ChatScreen extends StatefulWidget {
  final int?
  doctorId; // NOTE: For doctor view, this is the PATIENT's ID that doctor is chatting with
  final String? doctorName; // NOTE: For doctor view, this is the PATIENT's name
  final String? partnerName;
  final String? partnerRole;
  final String? partnerAvatar;
  final bool? isOnline;
  final String? patientBirthDate;

  const ChatScreen({
    super.key,
    this.doctorId,
    this.doctorName,
    this.partnerName,
    this.partnerRole,
    this.partnerAvatar,
    this.isOnline,
    this.patientBirthDate,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  int? _currentUserId; // Doctor's ID
  bool _isLoading = true;
  bool _isSessionEnded = false;
  int? _activeConsultationId; // Track if session has ended

  // Function to calculate age from birth date
  String calculateAge(String? birthDate) {
    if (birthDate == null || birthDate.isEmpty) {
      return '-';
    }

    try {
      DateTime birthDateTime = DateTime.parse(birthDate);
      DateTime now = DateTime.now();
      int age = now.year - birthDateTime.year;

      // Check if birthday hasn't occurred this year yet
      if (now.month < birthDateTime.month ||
          (now.month == birthDateTime.month && now.day < birthDateTime.day)) {
        age--;
      }

      return '$age tahun';
    } catch (e) {
      print('Error calculating age: $e');
      return '-';
    }
  }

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
            return timeB.compareTo(timeA); // Terbalik untuk reverse list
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
            return timeB.compareTo(timeA); // Terbalik untuk reverse list
          });
        });
      }
    }
  }

  Future<void> _initializeChat() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Cek apakah doctorId ada - jika tidak ada, tampilkan error
      if (widget.doctorId == null) {
        debugPrint(
          'Error: doctorId (patient ID) is null, cannot start chat session',
        );
        return;
      }

      // Bersihkan cache pesan WebSocket untuk user ini saat membuka chat
      ChatService.clearWebSocketMessageCache(widget.doctorId!);

      // Mendapatkan ID pengguna saat ini (dokter)
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userJson =
          prefs.getString('user_data') ?? prefs.getString('user');

      if (userJson == null) {
        debugPrint('❌ [Doctor Chat] User data not found in SharedPreferences');
        return;
      }

      try {
        final userData = json.decode(userJson);
        _currentUserId = userData['id'] ?? userData['user_id'];
        debugPrint('✅ [Doctor Chat] Current User ID: $_currentUserId');
      } catch (e) {
        debugPrint('❌ [Doctor Chat] Error parsing user data: $e');
        return;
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

          if (mounted) {
            setState(() {
              _activeConsultationId = activeConsultation?.consultationId;
            });
          }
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

            // Gabungkan pesan dari API dan lokal dengan deduplikasi
            // Gunakan Set ID pesan API untuk pengecekan cepat
            final apiMessageIds = messages.map((m) => m.id).toSet();

            // Filter pesan lokal yang belum ada di API
            final uniqueLocalMessages = localMessages.where((localMsg) {
              // Jika pesan lokal tidak punya ID (pending/offline), simpan
              if (localMsg.id == null) return true;
              // Jika ID pesan lokal tidak ada di API, simpan
              return !apiMessageIds.contains(localMsg.id);
            });

            List<Message> combinedMessages = [
              ...messages,
              ...uniqueLocalMessages,
            ];

            // Filter pesan hanya yang memiliki consultation_id yang cocok dengan konsultasi aktif saat ini
            int activeConsultationId = activeConsultation.consultationId!;
            combinedMessages = combinedMessages.where((message) {
              // Priority 1: Strict Check via ID
              if (message.consultationId != null) {
                return message.consultationId == activeConsultationId;
              } else if (message.toJson()['consultation_id'] != null) {
                return message.toJson()['consultation_id'] ==
                    activeConsultationId;
              } else {
                // Priority 2: Fallback Logic for untagged messages

                // If ID is null (pending local message), assume it belongs to current session
                if (message.id == null) return true;

                // Time-based check: If message is newer than the consultation start time, show it.
                // This covers locally saved messages that haven't been backfilled with ID yet.
                if (activeConsultation?.createdAt != null &&
                    message.timestamp != null) {
                  try {
                    final consultationStart = DateTime.parse(
                      activeConsultation!.createdAt!,
                    );
                    final messageTime = DateTime.parse(message.timestamp!);

                    // Allow slight buffer (e.g. 1 minute) for clock skew/latency
                    if (messageTime.isAfter(
                      consultationStart.subtract(const Duration(minutes: 1)),
                    )) {
                      return true;
                    }
                  } catch (e) {
                    // If date parsing fails, hide it to be safe, or show it?
                    // Let's hide to avoid showing very old history.
                    return false;
                  }
                }

                // Otherwise, it's likely an old history message -> Hide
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
              return timeB.compareTo(timeA); // Terbalik untuk reverse list
            });

            if (mounted) {
              setState(() {
                _messages = combinedMessages;
              });
            }
          } catch (e) {
            debugPrint('Gagal memuat pesan dari konsultasi aktif: $e');
            // Fallback ke endpoint umum jika endpoint aktif gagal
            try {
              final messages = await ChatService.getCombinedMessages(
                widget.doctorId!,
              ); // widget.doctorId adalah ID pasien
              if (mounted) {
                setState(() {
                  _messages = messages;
                });
              }
            } catch (fallbackError) {
              debugPrint('Fallback juga gagal: $fallbackError');
            }
          }
        } else {
          // Tidak ada konsultasi aktif, tetapi load history jika ada (untuk melihat chat masa lalu)
          debugPrint(
            'No active consultation found with patient ID: ${widget.doctorId}, loading history...',
          );
          try {
            final messages = await ChatService.getCombinedMessages(
              widget.doctorId!,
            );

            // Sort newest first for reverse list
            messages.sort((a, b) {
              DateTime timeA = DateTime.parse(
                a.timestamp ?? DateTime.now().toIso8601String(),
              );
              DateTime timeB = DateTime.parse(
                b.timestamp ?? DateTime.now().toIso8601String(),
              );
              return timeB.compareTo(timeA); // Terbalik untuk reverse list
            });

            if (mounted) {
              setState(() {
                _messages = messages;
              });
            }
          } catch (e) {
            debugPrint('Failed to load history messages: $e');
            if (mounted) {
              setState(() {
                _messages = [];
              });
            }
          }
        }
      } catch (e) {
        debugPrint('Failed to open consultation session: $e');
      }

      // Mendengarkan pesan real-time dengan pendekatan listener
      ChatService.addMessageListener(_handleNewMessage);

      // Tambahkan listener untuk update status konsultasi (termasuk penutupan konsultasi)
      ChatService.addStatusUpdateListener(_handleStatusUpdate);

      // Mark messages as read when chat is opened
      if (widget.doctorId != null) {
        ChatService.markMessagesAsReadForUser(widget.doctorId!);
      }

      // Update unread message count in notification tracker
      if (widget.doctorId != null) {
        // Clear any unread notifications for this user
        NotificationTrackerService().markAsRead(widget.doctorId!);
      }
    } catch (e) {
      debugPrint('Error in _initializeChat: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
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
        debugPrint('⚠️ [Doctor Chat] _currentUserId belum diinisialisasi');
        return;
      }

      debugPrint('📨 [Doctor Chat] Received message: $messageData');

      // Konversi ID ke String untuk perbandingan aman
      final senderIdStr = senderId.toString();
      final receiverIdStr = receiverId.toString();
      final currentUserIdStr = _currentUserId.toString();
      final patientIdStr = widget.doctorId
          .toString(); // widget.doctorId adalah ID Pasien

      // Hanya proses pesan jika itu dari pasien yang sedang diajak chat (dan bukan dari pengguna saat ini)
      // Atau pesan dikirim ke pengguna saat ini (tapi dari pasien)
      final isFromPatient =
          widget.doctorId != null && senderIdStr == patientIdStr;
      final isToCurrentUser = receiverIdStr == currentUserIdStr;

      if (isFromPatient && isToCurrentUser) {
        debugPrint('✅ [Doctor Chat] Accepting message from patient');
        // Ambil konsultasi aktif saat ini
        List<ConsultationModel.Consultation> activeConsultations =
            await ChatService.getActiveConsultations();
        ConsultationModel.Consultation? activeConsultation;
        for (var consultation in activeConsultations) {
          if (consultation.patient?.user?.id.toString() == patientIdStr) {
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
              messageData['consultation_id'].toString() ==
              activeConsultation.consultationId.toString();
        }

        if (!isFromActiveConsultation) {
          debugPrint(
            '⚠️ [Doctor Chat] Message flagged as not from active consultation but ACCEPTING for debugging',
          );
          // Jika pesan tidak dari konsultasi aktif, abaikan
          // return;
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
          consultationId:
              messageData['consultation_id'] ??
              activeConsultation?.consultationId, // Bind ke sesi aktif
        );

        // Tambahkan langsung ke state tanpa pengecekan duplikat untuk sekarang
        if (mounted && !_isSessionEnded) {
          // Check for duplicates before adding
          bool exists = _messages.any((msg) => msg.id == receivedMessage.id);
          if (!exists) {
            setState(() {
              _messages.insert(
                0,
                receivedMessage,
              ); // Insert at 0 for reverse list
            });
            // Simpan pesan ke local storage agar tidak hilang saat navigasi
            if (widget.doctorId != null) {
              ChatService.saveLocalMessage(widget.doctorId!, receivedMessage);
            }
          }
        }
      } else if (senderIdStr == currentUserIdStr &&
          receiverIdStr == patientIdStr) {
        debugPrint('🔄 [Doctor Chat] Updating status of sent message (echo)');
        // Ini adalah pesan yang dikirim dari dokter ke pasien dan di-echo oleh server WebSocket
        // Di sini kita bisa memperbarui status pesan lokal yang sudah dikirim sebelumnya
        final sentMessageId = messageData['id'];
        final messageType = messageData['type'] ?? 'text';

        // Jika ini adalah pesan resep ('prescription_link'), tambahkan ke UI agar dokter bisa melihatnya
        if (messageType == 'prescription_link') {
          // Buat pesan baru dari echo data dan tambahkan ke UI dokter
          final timestamp = messageData['timestamp'] != null
              ? DateTime.parse(messageData['timestamp'])
              : DateTime.now();

          final echoedMessage = Message(
            id: sentMessageId,
            senderId: senderId,
            receiverId: receiverId,
            message: content,
            type: messageType, // Gunakan type dari data
            timestamp: messageData['timestamp'],
            isRead: messageData['is_read'],
            senderName:
                messageData['sender_name'] ??
                messageData['sender_username'] ??
                'Unknown',
            isReceived: false, // Ini adalah pesan yang dikirim oleh dokter
            status: 'sent', // Status echo dari server
          );

          // Tambahkan pesan ke UI jika belum ada di daftar (untuk pesan resep baru)
          final existingIndex = _messages.indexWhere(
            (msg) => msg.id != null && msg.id == sentMessageId,
          );

          if (existingIndex == -1 && mounted && !_isSessionEnded) {
            setState(() {
              _messages.insert(
                0,
                echoedMessage,
              ); // Insert at 0 for reverse list
            });
          }
        } else {
          // Untuk pesan biasa, hanya update status pesan lokal yang sudah dikirim sebelumnya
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
    _focusNode.dispose();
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
    // Keep focus on the text field after sending
    _focusNode.requestFocus();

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
      consultationId: _activeConsultationId, // Bind ke sesi aktif
    );

    // Tambahkan ke list dan tampilkan di UI
    if (mounted && !_isSessionEnded) {
      setState(() {
        _messages.insert(0, localMessage); // Insert at 0 for reverse list
      });
    }

    // Scroll ke pesan terbaru (posisi 0.0 di reverse list)
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    // Simpan pesan ke local storage
    if (widget.doctorId != null) {
      ChatService.saveLocalMessage(widget.doctorId!, localMessage);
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
          // Update juga di penyimpanan lokal dengan status terbaru
          if (widget.doctorId != null) {
            ChatService.saveLocalMessage(widget.doctorId!, _messages[index]);
          }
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
    showModalBottomSheet(
      context: context,
      isDismissible: false, // Mencegah pengguna menutup popup dengan swipe
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon untuk sesi diakhiri
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Color(
                    0xFFFFE6E6,
                  ), // Warna latar merah muda untuk konsistensi tema
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.cancel,
                  size: 60,
                  color: Color(0xFFD32F2F), // Warna merah untuk penutupan sesi
                ),
              ),

              SizedBox(height: 24.0),

              // Judul popup
              Text(
                'Sesi Berhasil\nDitutup',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'InstrumentSans',
                  color: Colors.black,
                  height: 1.2,
                ),
              ),

              SizedBox(height: 12.0),

              // Pesan tambahan
              Text(
                'Anda telah mengakhiri sesi konsultasi dengan pasien',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'InstrumentSans',
                ),
              ),

              SizedBox(height: 32.0),

              // Tombol "Kembali ke Konsultasi"
              Container(
                width: double.infinity,
                height: 50,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFD32F2F),
                      Color(0xFFFF6B6B),
                    ], // Gradient merah
                  ),
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: TextButton(
                  onPressed: () {
                    // Tutup popup dan kembali ke halaman sebelumnya
                    Navigator.of(context).pop(); // Tutup bottom sheet
                    Navigator.pop(
                      context,
                    ); // Kembali ke halaman sebelumnya (halaman konsultasi)
                  },
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all<Color>(
                      Colors.transparent,
                    ),
                    shadowColor: WidgetStateProperty.all(Colors.transparent),
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ),
                  child: Text(
                    'Kembali ke Konsultasi',
                    style: TextStyle(
                      fontFamily: 'InstrumentSans',
                      fontSize: 15,
                      fontWeight: FontWeight.normal,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
                          reverse: true,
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
                              receiverId: message
                                  .receiverId, // Pass receiverId for consultation lookup
                              senderId: message
                                  .senderId, // Pass senderId for consultation lookup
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
                      focusNode: _focusNode,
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
                  // Validate patient ID before navigation
                  print("=== CEK DATA DARI CHAT ===");
                  print("1. ID Pasien (widget.doctorId): ${widget.doctorId}");
                  print(
                    "2. ID Konsultasi (_activeConsultationId): $_activeConsultationId",
                  );
                  print("============================");
                  if (widget.doctorId == null || widget.doctorId! <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ID Pasien tidak valid'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PrescriptionScreen(
                        patientId:
                            widget.doctorId, // Jika doctorId adalah ID Pasien
                        patientName: widget.partnerName,
                        consultationId: _activeConsultationId,
                        patientBirthDate: widget.patientBirthDate,
                      ),
                    ),
                  );
                },
              ),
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
  final int? receiverId; // Add receiverId parameter for consultation lookup
  final int? senderId; // Add senderId parameter for consultation lookup

  const ChatBubble({
    super.key,
    required this.text,
    required this.time,
    required this.isMe,
    this.isSeen = false,
    this.type, // Add type parameter
    this.receiverId, // Add receiverId parameter
    this.senderId, // Add senderId parameter
  });

  @override
  Widget build(BuildContext context) {
    DateTime timestamp;
    try {
      timestamp = time.isNotEmpty
          ? DateTime.parse(time).toLocal()
          : DateTime.now();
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
          color: isMe ? const Color(0xFF2158A1) : Colors.white,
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
            // Conditional widgets using spread operators
            ...[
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
              else if (type == 'prescription_link')
                // Display prescription link message
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 5),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple[200]!, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.medical_services,
                            color: Colors.purple,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isMe ? 'Resep Tersedia' : 'Resep Baru Tersedia',
                              style: TextStyle(
                                color: Colors.purple[700],
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isMe
                            ? 'Anda telah membuat resep untuk pasien. Tekan untuk melihat detail resep.'
                            : 'Dokter telah membuat resep untuk Anda. Tekan untuk melihat detail resep.',
                        style: TextStyle(
                          color: Colors.purple[600],
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Clickable button to navigate to prescription detail
                      InkWell(
                        onTap: () {
                          // Navigate to prescription list screen
                          // For doctor, this should show the prescriptions created for this patient
                          // For now, we'll navigate to the prescription list
                          Navigator.pushNamed(context, '/resep');
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.purple[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.purple[300]!),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Lihat Resep',
                                style: TextStyle(
                                  color: Colors.purple[700],
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Display text if message type is not image or prescription
                Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8, top: 8),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: isMe
                          ? Color.fromARGB(221, 255, 255, 255)
                          : Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ),
            ],
            Padding(
              padding: const EdgeInsets.only(right: 8, bottom: 4, top: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeString,
                    style: TextStyle(
                      color: isMe
                          ? Color.fromARGB(221, 212, 212, 212)
                          : const Color.fromARGB(255, 35, 35, 35),
                      fontSize: 11,
                    ),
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
