# Dokumentasi Fitur Chat Real-Time DentaLink

## Deskripsi
Fitur chat real-time telah diimplementasikan untuk memungkinkan komunikasi langsung antara pasien dan dokter dalam aplikasi DentaLink. Fitur ini menggunakan WebSocket untuk komunikasi real-time dan API untuk menyimpan riwayat pesan.

## Arsitektur
- **Frontend**: Flutter (DentaLink app)
- **Backend**: Laravel API + Socket.IO server
- **Komunikasi Real-time**: WebSocket melalui socket_io_client
- **Penyimpanan Data**: API endpoints untuk riwayat pesan

## Layanan Inti

### 1. WebSocketService
- Mengelola koneksi WebSocket ke server
- Mengirim dan menerima pesan real-time
- Menangani status online/offline pengguna

### 2. MessageService
- Mengelola API calls untuk pesan
- Mengambil riwayat pesan
- Mengirim pesan ke server
- Mengambil daftar kontak/dokter

### 3. NotificationService
- Menampilkan notifikasi lokal untuk pesan baru
- Mengelola izin notifikasi

### 4. ChatService
- Menggabungkan semua layanan chat
- Menyediakan interface tunggal untuk fitur chat
- Mengelola inisialisasi dan cleanup

## Model Data

### Message
- id: ID pesan
- senderId: ID pengirim
- receiverId: ID penerima
- message: Isi pesan
- type: Jenis pesan (text, image, file)
- timestamp: Waktu pengiriman
- isRead: Status sudah dibaca

### User
- id: ID pengguna
- name: Nama pengguna
- email: Email pengguna
- role: Peran (doctor/patient)
- avatar: URL avatar
- isOnline: Status online

## Implementasi di UI

### ChatScreen
- Menampilkan percakapan antara dua pengguna
- Menyediakan input untuk mengirim pesan
- Menampilkan status pengiriman
- Mengelola koneksi WebSocket

### ConsultationScreen (Pasien)
- Menampilkan daftar dokter yang tersedia
- Menggunakan MessageService untuk mengambil daftar dokter
- Menghubungkan ke ChatScreen saat memilih dokter

### Konsultasi (Dokter)
- Menampilkan daftar pasien yang pernah menghubungi
- Menggunakan MessageService untuk mengambil daftar pasien
- Menghubungkan ke ChatScreen saat memilih pasien

## Dependensi yang Diperlukan
- socket_io_client: ^2.0.1
- http: ^1.1.0
- shared_preferences: ^2.2.2
- uuid: ^4.3.3
- hive: ^2.2.3
- hive_flutter: ^1.1.0
- flutter_local_notifications: ^17.2.2

## Inisialisasi
ChatService diinisialisasi di main() function sebelum aplikasi dijalankan untuk memastikan semua layanan siap digunakan.

## Konfigurasi Backend
Pastikan untuk mengganti URL server di:
- WebSocketService: ganti URL server socket.io Anda
- MessageService: ganti URL API Anda

## Status Implementasi
Fitur chat real-time telah berhasil diintegrasikan ke dalam versi dentalink2 dengan mempertahankan struktur aslinya.