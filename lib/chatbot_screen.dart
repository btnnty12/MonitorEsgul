import 'package:flutter/material.dart';

/// Model untuk pertanyaan yang tersedia dalam list
class LockedQuestion {
  final int id;
  final String title;
  final IconData icon;
  final String answer;

  const LockedQuestion({
    required this.id,
    required this.title,
    required this.icon,
    required this.answer,
  });
}

/// Model pesan dalam riwayat chat
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<LockedQuestion>? actionSuggestions;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionSuggestions,
  });
}

class ChatbotScreen extends StatefulWidget {
  final bool isEmbedded;
  const ChatbotScreen({super.key, this.isEmbedded = false});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  late final List<LockedQuestion> _lockedQuestions;

  @override
  void initState() {
    super.initState();
    _initQuestions();
    _addInitialBotGreeting();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initQuestions() {
    _lockedQuestions = [
      // 1. Rekomendasi Lokasi Terbaik
      const LockedQuestion(
        id: 1,
        title: 'Lokasi mana yang paling direkomendasikan untuk Zoom / rapat online?',
        icon: Icons.star_rounded,
        answer: '🎯 Rekomendasi Lokasi Terbaik untuk Zoom di Kampus Esa Unggul:\n\n'
            '🥇 1. Perpustakaan (Lantai 2 & 3):\n'
            '• Suasana tenang, interferensi minimal, dan latensi TCP sangat rendah (< 40 ms).\n'
            '• Sangat kondusif untuk menyimak materi kuliah, webinar, maupun ujian online.\n\n'
            '🥈 2. Lantai 8 Gedung A:\n'
            '• Jauh dari keramaian lantai dasar sehingga Access Point tidak overload oleh banyak perangkat.\n'
            '• Kecepatan download & upload stabil untuk kebutuhan presentasi video.\n\n'
            '🥉 3. Esa Corner & Gedung C:\n'
            '• Tersedia fasilitas stopkontak listrik yang memadai.\n'
            '• Cocok untuk kerja kelompok daring (disarankan pilih jam sepi pagi/sore).\n\n'
            '💡 Tips: Pastikan sinyal RSSI di HP Anda berkisar antara -30 s/d -67 dBm untuk koneksi tanpa putus.',
      ),

      // 2. Standar Metrik WiFi (Ping, Download, Upload, RSSI)
      const LockedQuestion(
        id: 2,
        title: 'Berapa standar kecepatan & Ping yang ideal untuk Zoom tanpa lag?',
        icon: Icons.speed_rounded,
        answer: '⚡Standar Kualitas Jaringan untuk Zoom Lancar:\n\n'
            '• Latency / TCP Connect (Ping):\n'
            '   - 🟢 < 50 ms: Sangat bagus, audio & video real-time tanpa delay.\n'
            '   - 🟡 50 - 100 ms: Cukup baik untuk menyimak materi.\n'
            '   - 🔴 > 100 ms: Rentan delay dan suara patah-patah.\n\n'
            '• Download Speed:\n'
            '   - Minimal 5.0 Mbps untuk 720p.\n'
            '   - Ideal 10.0+ Mbps untuk screen sharing resolusi tinggi.\n\n'
            '• Upload Speed (Sangat Penting!):\n'
            '   - Minimal 3.0 - 5.0 Mbps agar kamera dan suara Anda tidak putus-putus saat berbicara/presentasi.\n\n'
            '• Kekuatan Sinyal (RSSI):\n'
            '   - -30 s/d -67 dBm: Sinyal kuat (dekat Access Point).\n'
            '   - -70 s/d -80 dBm: Sinyal sedang.\n'
            '   - < -80 dBm: Sinyal lemah / sering disconnect.',
      ),

      // 3. Troubleshooting SSID / RSSI
      const LockedQuestion(
        id: 3,
        title: 'Mengapa nama WiFi (SSID) atau sinyal RSSI tidak muncul / tidak tersedia?',
        icon: Icons.wifi_off_rounded,
        answer: '📶Penyebab SSID / RSSI "Tidak tersedia":\n\n'
            'Mulai dari Android 9 ke atas (terutama Android 10+), kebijakan privasi mewajibkan aplikasi memiliki Izin Lokasi (Location Permission) dan GPS HP aktif untuk membaca nama SSID dan kekuatan RSSI.\n\n'
            '🛠️Langkah Solusi:\n'
            '1. Buka Pengaturan HP ➔ Aplikasi ➔ NetMonitor.\n'
            '2. Masuk ke menu Izin / Permissions ➔ Izinkan Lokasi ("Izinkan saat aplikasi digunakan").\n'
            '3. Pastikan fitur Lokasi / GPS di HP Anda dalam kondisi menyala.\n'
            '4. Kembali ke aplikasi dan tekan tombol "Baca ulang informasi WiFi" atau ikon Refresh di pojok kanan atas.',
      ),

      // 4. Panduan Melakukan Survei
      const LockedQuestion(
        id: 4,
        title: 'Bagaimana cara melakukan survei baru dan menyimpan hasilnya?',
        icon: Icons.add_chart_rounded,
        answer: '📝 Panduan Praktis Melakukan Survei WiFi:\n\n'
            '1. Pilih Lokasi:\n'
            '   Buka tab Survei, lalu pilih 1 dari 15 lokasi kampus (misal: Perpustakaan, Kantin, Gedung Teknik).\n\n'
            '2. Cek Koneksi WiFi:\n'
            '   Pastikan HP Anda sudah terhubung ke WiFi kampus Esa Unggul (bukan paket data seluler).\n\n'
            '3. Mulai Pengukuran:\n'
            '   Tekan tombol biru "Mulai pengukuran". Tunggu beberapa detik hingga estimasi Latency, Download, dan Upload selesai.\n\n'
            '4. Isi Catatan:\n'
            '   Tuliskan kondisi fisik ruangan (contoh:Banyak stopkontak, ruangan adem, agak ramai).\n\n'
            '5. Simpan Hasil:\n'
            '   Tekan tombol "Simpan hasil survei". Data otomatis tersimpan di SQLite HP dan langsung masuk ke peringkat tab Rekomendasi!',
      ),

      // 5. Frekuensi Survei & Akurasi
      const LockedQuestion(
        id: 5,
        title: 'Berapa kali sebaiknya melakukan survei di setiap lokasi kampus?',
        icon: Icons.analytics_rounded,
        answer: '📊 Tips Pengambilan Sampel untuk Hasil Akurat:\n\n'
            'Beban jaringan WiFi kampus bersifat dinamis karena kepadatan mahasiswa dan dosen berubah sepanjang hari.\n\n'
            'Disarankan mengukur minimal 2 hingga 3 kali per lokasi dengan pembagian waktu:\n'
            '• ☀️ Pagi hari (08.30 - 10.00): Jam awal kuliah (beban normal).\n'
            '• 🕛 Siang hari (11.30 - 13.30): Jam istirahat & makan siang (beban puncak/ramai).\n'
            '• 🌆 Sore hari (16.00 - 18.00): Jam kelas sore / pulang.\n\n'
            'Dengan mengambil sampel di beberapa jam berbeda, skor rekomendasi heuristik yang dihitung aplikasi akan jauh lebih akurat dan objektif!',
      ),

      // 6. Ucapan Terima Kasih
      const LockedQuestion(
        id: 6,
        title: 'Terima kasih',
        icon: Icons.thumb_up_alt_outlined,
        answer: 'Sama-sama! Senang bisa membantu Anda. 😊\n\n'
            'Semoga koneksi WiFi di kampus selalu lancar untuk perkuliahan dan rapat online Anda. Jangan ragu untuk memilih pertanyaan lain jika membutuhkan informasi tambahan!',
      ),
    ];
  }

  void _addInitialBotGreeting() {
    _messages.add(
      ChatMessage(
        text: 'Halo! Saya Asisten NetMonitor Kampus\n\n'
            'Saya siap membantu memberikan rekomendasi lokasi terbaik untuk Zoom serta penjelasan teknis seputar Wifi kampus.',
        isUser: false,
        timestamp: DateTime.now(),
        actionSuggestions: _lockedQuestions,
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 200,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Menangani pemilihan pertanyaan - LANGSUNG INSTAN TANPA DELAY / SPINNER
  void _handleAskQuestion(LockedQuestion q) {
    setState(() {
      // 1. Tambahkan pesan pertanyaan dari user
      _messages.add(
        ChatMessage(
          text: q.title,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );

      // 2. Tambahkan jawaban asisten langsung siap pakai tanpa jeda
      _messages.add(
        ChatMessage(
          text: q.answer,
          isUser: false,
          timestamp: DateTime.now(),
          actionSuggestions: _lockedQuestions,
        ),
      );
    });

    _scrollToBottom();
  }

  void _resetChat() {
    setState(() {
      _messages.clear();
      _addInitialBotGreeting();
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        // Daftar Pesan Chat & Pilihan Pertanyaan Berurutan
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final isLatestBot = !(_messages[index].isUser) &&
                  (index == _messages.length - 1 ||
                      (index == _messages.length - 2 && _messages.last.isUser));
              return _buildMessageItem(_messages[index], showActions: isLatestBot);
            },
          ),
        ),
      ],
    );

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: const Row(
          children: [
            CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFF1769AA),
              child: Icon(Icons.support_agent_rounded, color: Colors.white, size: 20),
            ),
            SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tanya Kami',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Asisten NetMonitor Kampus',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mulai Ulang Chat',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: _resetChat,
          ),
        ],
      ),
      body: SafeArea(
        child: content,
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage msg, {bool showActions = true}) {
    final isUser = msg.isUser;
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bgColor = isUser ? const Color(0xFF1769AA) : Colors.white;
    final textColor = isUser ? Colors.white : const Color(0xFF1F2937);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser) ...[
                const CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xFF1769AA),
                  child: Icon(
                    Icons.support_agent_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                      bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.45,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              if (isUser) ...[
                const SizedBox(width: 8),
                const CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xFF0D47A1),
                  child: Icon(Icons.person, color: Colors.white, size: 18),
                ),
              ],
            ],
          ),

          // Pilihan pertanyaan berurutan ke bawah (Vertikal seperti tampilan chat)
          if (!isUser && showActions && msg.actionSuggestions != null && msg.actionSuggestions!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 38),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Pilih pertanyaan:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                  ...msg.actionSuggestions!.map((q) {
                    final isThankYou = q.title.toLowerCase().contains('terima kasih');
                    return Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      child: Material(
                        color: isThankYou ? const Color(0xFFF0FDF4) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _handleAskQuestion(q),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isThankYou
                                    ? const Color(0xFF86EFAC)
                                    : const Color(0xFF1769AA).withValues(alpha: 0.22),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: isThankYou
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFE8F1FA),
                                  child: Icon(
                                    q.icon,
                                    size: 15,
                                    color: isThankYou
                                        ? const Color(0xFF16A34A)
                                        : const Color(0xFF1769AA),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    q.title,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: isThankYou
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFF1E3A8A),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: isThankYou
                                      ? const Color(0xFF16A34A)
                                      : const Color(0xFF1769AA),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
