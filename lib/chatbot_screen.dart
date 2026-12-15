import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'chat_faq.dart';

/// Snapshot kondisi jaringan WiFi & metrik pengukuran terbaru.
class NetworkSnapshot {
  final String ssid;
  final int? rssi;
  final String ip;
  final double? pingMs;
  final double? downloadMbps;
  final double? uploadMbps;

  const NetworkSnapshot({
    required this.ssid,
    required this.rssi,
    required this.ip,
    this.pingMs,
    this.downloadMbps,
    this.uploadMbps,
  });

  bool get hasWifi =>
      ssid.isNotEmpty && ssid != 'Tidak tersedia' && ssid != 'Belum dibaca';

  String get signalQualityLabel {
    if (rssi == null) return 'Tidak tersedia';
    if (rssi! >= -67) return 'Kuat';
    if (rssi! >= -80) return 'Sedang';
    return 'Lemah';
  }

  ZoomReadiness evaluateZoomReadiness() {
    if (!hasWifi && pingMs == null) {
      return ZoomReadiness.unknown;
    }
    final ping = pingMs;
    final signal = rssi;
    final down = downloadMbps;
    final up = uploadMbps;

    final poorPing = ping != null && ping > 110;
    final poorSignal = signal != null && signal < -80;
    final poorSpeed = (down != null && down < 3.0) || (up != null && up < 1.5);
    if (poorPing || poorSignal || poorSpeed) {
      return ZoomReadiness.poor;
    }

    final goodPing = ping == null || ping < 55;
    final goodSignal = signal == null || signal >= -67;
    final goodDown = down == null || down >= 5.0;
    final goodUp = up == null || up >= 3.0;

    if (ping != null && goodPing && goodSignal && goodDown && goodUp) {
      return ZoomReadiness.ready;
    }
    if (ping != null || signal != null) {
      return ZoomReadiness.fair;
    }
    return ZoomReadiness.unknown;
  }
}

enum ZoomReadiness { ready, fair, poor, unknown }

/// Statistik hasil survei per lokasi kampus dari database lokal.
class LocationSurveyStat {
  final String location;
  final double avgScore;
  final int sampleCount;
  final double? avgPing;
  final double? avgDownload;
  final double? avgUpload;
  final String? latestNote;

  const LocationSurveyStat({
    required this.location,
    required this.avgScore,
    required this.sampleCount,
    this.avgPing,
    this.avgDownload,
    this.avgUpload,
    this.latestNote,
  });
}

/// Tombol aksi cepat / follow-up interaktif di chat.
class QuickAction {
  final String id;
  final String label;
  final String query;
  final IconData icon;
  final Color color;

  const QuickAction({
    required this.id,
    required this.label,
    required this.query,
    required this.icon,
    required this.color,
  });
}

/// Jenis kartu visual interaktif di dalam gelembung balasan bot.
enum ChatCardType {
  none,
  welcomeOverview,
  liveDiagnostic,
  spotRecommendation,
  avoidSpots,
  zoomStandards,
  troubleshootSsid,
  surveyGuide,
  locationDetail,
  myStats,
  lockedGuide,
  faqMenu,
}

/// Model pesan dalam riwayat chat.
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final ChatCardType cardType;
  final NetworkSnapshot? diagnosticSnapshot;
  final String? targetLocation;
  final List<QuickAction> followUps;
  final bool? isHelpful;
  final List<String> guideSteps;
  final String? guideNote;
  final String? faqCategoryId;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.cardType = ChatCardType.none,
    this.diagnosticSnapshot,
    this.targetLocation,
    this.followUps = const [],
    this.isHelpful,
    this.guideSteps = const [],
    this.guideNote,
    this.faqCategoryId,
  });

  ChatMessage copyWith({
    bool? isHelpful,
    List<QuickAction>? followUps,
  }) {
    return ChatMessage(
      id: id,
      text: text,
      isUser: isUser,
      timestamp: timestamp,
      cardType: cardType,
      diagnosticSnapshot: diagnosticSnapshot,
      targetLocation: targetLocation,
      followUps: followUps ?? this.followUps,
      isHelpful: isHelpful ?? this.isHelpful,
      guideSteps: guideSteps,
      guideNote: guideNote,
      faqCategoryId: faqCategoryId,
    );
  }
}

class _CampusSpotInsight {
  final String category;
  final String environment;
  final String tip;
  final IconData icon;

  const _CampusSpotInsight({
    required this.category,
    required this.environment,
    required this.tip,
    required this.icon,
  });
}

const _defaultCampusLocations = <String>[
  'Belakang masjid',
  'Gedung Teknik',
  'Kantin',
  'Perpustakaan',
  'Esa Corner',
  'Parkiran sebelah klinik',
  'Pintu belakang Universitas Esa Unggul',
  'Ballroom',
  'Lapangan',
  'Gedung C',
  'Danau jauh',
  'Lobby Gedung A',
  'Lantai 8 Gedung A',
  'Parkiran depan',
  'Gedung E',
];

const Map<String, _CampusSpotInsight> _campusInsights = {
  'Perpustakaan': _CampusSpotInsight(
    category: 'Indoor Tenang • Top Spot',
    environment: 'Tenang, ber-AC, minim noise mic',
    tip:
        'Lantai 2 & 3 sangat ideal untuk Zoom kuliah, webinar, dan ujian online dengan ping rendah.',
    icon: Icons.local_library_rounded,
  ),
  'Lantai 8 Gedung A': _CampusSpotInsight(
    category: 'Indoor Tinggi • Stabil',
    environment: 'Relatif sepi dari keramaian lantai dasar',
    tip:
        'Access Point tidak mudah overload, stabil untuk upload kamera & screen sharing.',
    icon: Icons.apartment_rounded,
  ),
  'Esa Corner': _CampusSpotInsight(
    category: 'Coworking Kampus',
    environment: 'Banyak colokan listrik & meja diskusi',
    tip:
        'Nyaman untuk kerja kelompok Zoom; hindari jam makan siang agar bandwidth lebih lega.',
    icon: Icons.bolt_rounded,
  ),
  'Gedung C': _CampusSpotInsight(
    category: 'Area Kuliah Indoor',
    environment: 'Tersedia stopkontak di beberapa sudut',
    tip: 'Bagus di pagi/sore hari di luar jam pergantian kelas.',
    icon: Icons.school_rounded,
  ),
  'Lobby Gedung A': _CampusSpotInsight(
    category: 'Area Publik Indoor',
    environment: 'Mudah diakses, lalu-lalang ramai',
    tip:
        'Cocok untuk meeting singkat dengan headset; jam sibuk bisa membuat ping naik.',
    icon: Icons.meeting_room_rounded,
  ),
  'Gedung Teknik': _CampusSpotInsight(
    category: 'Area Akademik',
    environment: 'Cukup kondusif di sekitar ruang kelas/lab',
    tip: 'Pastikan indikator RSSI >= -67 dBm sebelum menyalakan kamera Zoom.',
    icon: Icons.engineering_rounded,
  ),
  'Gedung E': _CampusSpotInsight(
    category: 'Area Kelas',
    environment: 'Tenang saat tidak ada jadwal kuliah padat',
    tip: 'Baik untuk menyimak materi kuliah daring atau rapat organisasi.',
    icon: Icons.domain_rounded,
  ),
  'Ballroom': _CampusSpotInsight(
    category: 'Aula Besar',
    environment: 'Ruang luas dengan kapasitas besar',
    tip:
        'Kualitas sinyal sangat bergantung pada posisi terhadap Access Point & kepadatan acara.',
    icon: Icons.event_seat_rounded,
  ),
  'Kantin': _CampusSpotInsight(
    category: 'Area Ramai',
    environment: 'Bising & padat saat 11.30–13.30',
    tip:
        'Kurang ideal untuk presentasi karena noise & rebutan bandwidth. Pilih pagi/sore jika terpaksa.',
    icon: Icons.restaurant_rounded,
  ),
  'Belakang masjid': _CampusSpotInsight(
    category: 'Semi-Outdoor Tenang',
    environment: 'Teduh dan relatif tenang',
    tip:
        'Cek kestabilan sinyal RSSI dan upload sebelum memulai panggilan video.',
    icon: Icons.mosque_rounded,
  ),
  'Lapangan': _CampusSpotInsight(
    category: 'Outdoor Terbuka',
    environment: 'Terbuka & rawan angin/bising',
    tip: 'Sinyal WiFi dari gedung sekitar sering melemah di area terbuka.',
    icon: Icons.sports_soccer_rounded,
  ),
  'Danau jauh': _CampusSpotInsight(
    category: 'Outdoor Pinggiran',
    environment: 'Jauh dari pusat Access Point gedung',
    tip:
        'Berisiko tinggi lag atau disconnect; sebaiknya pindah ke dalam gedung untuk Zoom.',
    icon: Icons.water_rounded,
  ),
  'Parkiran depan': _CampusSpotInsight(
    category: 'Area Outdoor Depan',
    environment: 'Terbuka & banyak aktivitas kendaraan',
    tip:
        'Hanya disarankan untuk cek pesan singkat, kurang cocok untuk Zoom stabil.',
    icon: Icons.local_parking_rounded,
  ),
  'Parkiran sebelah klinik': _CampusSpotInsight(
    category: 'Area Outdoor Samping',
    environment: 'Area transisi luar gedung',
    tip:
        'Lakukan tes ping cepat terlebih dahulu bila harus online dari area ini.',
    icon: Icons.local_hospital_rounded,
  ),
  'Pintu belakang Universitas Esa Unggul': _CampusSpotInsight(
    category: 'Gerbang Belakang',
    environment: 'Akses keluar-masuk kampus',
    tip:
        'Jarak dari AP gedung bervariasi; periksa RSSI agar tidak putus di tengah rapat.',
    icon: Icons.door_back_door_rounded,
  ),
};

class ChatbotScreen extends StatefulWidget {
  final bool isEmbedded;
  final NetworkSnapshot? networkSnapshot;
  final List<LocationSurveyStat> locationStats;
  final List<String> campusLocations;
  final Future<NetworkSnapshot> Function()? onRunQuickDiagnostic;
  final Future<void> Function()? onRefreshWifi;
  final void Function(int tabIndex, {String? selectedLocation})? onNavigateTab;

  const ChatbotScreen({
    super.key,
    this.isEmbedded = false,
    this.networkSnapshot,
    this.locationStats = const [],
    this.campusLocations = _defaultCampusLocations,
    this.onRunQuickDiagnostic,
    this.onRefreshWifi,
    this.onNavigateTab,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final List<ChatMessage> _messages = [];

  late final AnimationController _typingDotController;
  late final AnimationController _pulseController;

  bool _isTyping = false;
  bool _isCheckingLive = false;
  bool _hasInputText = false;
  NetworkSnapshot? _latestLiveSnapshot;
  int _msgSeq = 0;

  static const _primaryBlue = Color(0xFF1769AA);
  static const _deepBlue = Color(0xFF0F3D6E);
  static const _skyBlue = Color(0xFF0284C7);
  static const _canvasBg = Color(0xFFEAF1FF);

  NetworkSnapshot get _activeSnapshot =>
      _latestLiveSnapshot ??
      widget.networkSnapshot ??
      const NetworkSnapshot(ssid: 'Belum dibaca', rssi: null, ip: '-');

  @override
  void initState() {
    super.initState();
    _typingDotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _inputController.addListener(() {
      final hasText = _inputController.text.trim().isNotEmpty;
      if (hasText != _hasInputText) {
        setState(() => _hasInputText = hasText);
      }
    });
    _addInitialBotGreeting();
  }

  @override
  void didUpdateWidget(covariant ChatbotScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.networkSnapshot != oldWidget.networkSnapshot &&
        widget.networkSnapshot != null) {
      _latestLiveSnapshot = widget.networkSnapshot;
    }
  }

  @override
  void dispose() {
    _typingDotController.dispose();
    _pulseController.dispose();
    _scrollController.dispose();
    _inputController.dispose();
    _inputFocusNode.dispose();
    super.dispose();
  }

  String _nextId() =>
      'msg_${++_msgSeq}_${DateTime.now().millisecondsSinceEpoch}';

  void _addInitialBotGreeting() {
    _messages.add(
      ChatMessage(
        id: _nextId(),
        text: 'Ada yang bisa saya bantu?',
        isUser: false,
        timestamp: DateTime.now(),
        cardType: ChatCardType.welcomeOverview,
        diagnosticSnapshot: _activeSnapshot,
        followUps: const [
          QuickAction(
            id: 'f_live',
            label: 'Cek sinyal Zoom sekarang',
            query: 'Apakah WiFi saya sekarang cukup untuk Zoom?',
            icon: Icons.videocam_rounded,
            color: Color(0xFF0F766E),
          ),
          QuickAction(
            id: 'f_best',
            label: 'Rekomendasi dari survei',
            query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
            icon: Icons.place_rounded,
            color: Color(0xFFB45309),
          ),
          QuickAction(
            id: 'open_catalog',
            label: 'Semua pertanyaan',
            query: '',
            icon: Icons.menu_book_rounded,
            color: Color(0xFF1769AA),
          ),
        ],
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Future<void> _submitUserQuery(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isTyping) return;

    _inputController.clear();
    setState(() {
      _messages.add(
        ChatMessage(
          id: _nextId(),
          text: text,
          isUser: true,
          timestamp: DateTime.now(),
        ),
      );
      _isTyping = true;
    });
    _scrollToBottom();

    await _processAndReply(text);
  }

  Future<void> _processAndReply(String query) async {
    final exact = matchExactFaq(query);
    if (exact != null) {
      await _dispatchFaq(exact);
      return;
    }

    final category = categoryByTitle(query);
    if (category != null) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!mounted) return;
      _replyWithFaqMenu(category);
      return;
    }

    final q = query.toLowerCase().replaceAll(RegExp(r'[^\w\s]'), ' ').trim();

    // 1. Cek Live Connection Intent
    if (_matchesAny(q, [
      'cek koneksi',
      'cek wifi',
      'tes ping',
      'tes koneksi',
      'koneksi saya',
      'wifi saya',
      'kuat buat zoom',
      'bagus ga',
      'lancar ga',
      'status wifi',
      'cek sinyal',
      'lemot',
      'lag',
    ])) {
      await _handleLiveDiagnosticFlow();
      return;
    }

    // Jeda singkat agar terasa natural & responsif
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;

    // 2. Cek apakah menanyakan lokasi kampus spesifik
    final matchedLocation = _matchCampusLocation(q);
    if (matchedLocation != null) {
      _replyWithLocationDetail(matchedLocation);
      return;
    }

    // 3. Statistik / Data survei user
    if (_matchesAny(q, [
      'data saya',
      'survei saya',
      'riwayat',
      'statistik',
      'hasil survei',
      'berapa lokasi',
      'sudah survei',
      'ringkasan',
    ])) {
      _replyWithMyStats();
      return;
    }

    if (_matchesAny(q, [
      'hindari',
      'jangan zoom',
      'tempat terburuk',
      'paling lemah',
      'lokasi terburuk',
      'paling jelek',
    ])) {
      _replyWithAvoidSpots();
      return;
    }

    // 4. Rekomendasi Spot Terbaik
    if (_matchesAny(q, [
      'rekomendasi',
      'spot terbaik',
      'lokasi terbaik',
      'tempat zoom',
      'paling bagus',
      'dimana',
      'di mana',
      'ranking',
      'peringkat',
      'terbaik',
      'mana yang',
      'cocok untuk zoom',
    ])) {
      _replyWithRecommendations();
      return;
    }

    final locked = matchFaqKeyword(q);
    if (locked != null) {
      _replyWithLockedGuide(locked);
      return;
    }

    // 5. Standar Kecepatan & Ping
    if (_matchesAny(q, [
      'standar',
      'ideal',
      'minimal',
      'kecepatan',
      'ping',
      'download',
      'upload',
      'rssi',
      'dbm',
      'mbps',
      'syarat',
      'metrik',
    ])) {
      _replyWithStandards();
      return;
    }

    // 6. Troubleshooting SSID / RSSI
    if (_matchesAny(q, [
      'ssid',
      'rssi tidak',
      'tidak muncul',
      'nama wifi',
      'izin lokasi',
      'gps',
      'permission',
    ])) {
      _replyWithTroubleshoot();
      return;
    }

    // 7. Cara Survei & Frekuensi
    if (_matchesAny(q, [
      'cara survei',
      'melakukan survei',
      'bagaimana cara',
      'panduan',
      'tutorial',
      'simpan',
      'berapa kali',
      'frekuensi',
      'kapan survei',
      'jam berapa',
    ])) {
      _replyWithSurveyGuide();
      return;
    }

    // 8. Ucapan Terima Kasih
    if (_matchesAny(q, [
      'terima kasih',
      'makasih',
      'thanks',
      'thank you',
      'mantap',
      'keren',
      'sip',
      'oke',
      'siap',
    ])) {
      _addBotMessage(
        text:
            'Sama-sama. Kalau sebentar lagi ada Zoom, cek sinyal di tempat dudukmu dulu. Kalau angkanya lemah, pindah ke lokasi dengan skor lebih tinggi sebelum rapat dimulai.',
        followUps: const [
          QuickAction(
            id: 'thx_live',
            label: 'Cek Koneksi Lagi',
            query: 'Cek koneksi WiFi saya sekarang',
            icon: Icons.bolt_rounded,
            color: Color(0xFF0284C7),
          ),
          QuickAction(
            id: 'thx_spots',
            label: 'Lihat Spot Terbaik',
            query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
            icon: Icons.emoji_events_rounded,
            color: Color(0xFFD97706),
          ),
        ],
      );
      return;
    }

    // 9. Sapaan / Bantuan Umum
    if (_matchesAny(q, [
      'halo',
      'hai',
      'hi',
      'pagi',
      'siang',
      'sore',
      'malam',
      'assalamualaikum',
      'bisa apa',
      'help',
      'bantu',
      'siapa',
    ])) {
      _addBotMessage(
        text:
            'Hai! Aku Asisten NetMonitor Kampus. Kamu bisa langsung tanya pakai bahasa santai, misalnya:\n• "WiFi sekarang kuat buat Zoom?"\n• "Gimana sinyal di Kantin?"\n• "Lihat data survei saya"',
        cardType: ChatCardType.welcomeOverview,
        diagnosticSnapshot: _activeSnapshot,
      );
      return;
    }

    _addBotMessage(
      text: 'Saya bisa bantu cek WiFi atau rekomendasi lokasi.',
      followUps: const [
        QuickAction(
          id: 'open_catalog',
          label: 'Buka semua pertanyaan',
          query: '',
          icon: Icons.menu_book_rounded,
          color: Color(0xFF1769AA),
        ),
        QuickAction(
          id: 'fb_live',
          label: 'Cek sinyal Zoom',
          query: 'Apakah WiFi saya sekarang cukup untuk Zoom?',
          icon: Icons.videocam_rounded,
          color: Color(0xFF0F766E),
        ),
        QuickAction(
          id: 'fb_best',
          label: 'Rekomendasi tempat',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.place_rounded,
          color: Color(0xFFB45309),
        ),
      ],
    );
  }

  Future<void> _dispatchFaq(FaqEntry entry) async {
    switch (entry.kind) {
      case FaqKind.liveSignal:
        await _handleLiveDiagnosticFlow();
        return;
      case FaqKind.recommendation:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithRecommendations();
        return;
      case FaqKind.avoidSpots:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithAvoidSpots();
        return;
      case FaqKind.myStats:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithMyStats();
        return;
      case FaqKind.standards:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithStandards();
        return;
      case FaqKind.troubleshoot:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithTroubleshoot();
        return;
      case FaqKind.surveyGuide:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithSurveyGuide();
        return;
      case FaqKind.locked:
        await Future<void>.delayed(const Duration(milliseconds: 280));
        if (!mounted) return;
        _replyWithLockedGuide(entry);
        return;
    }
  }

  void _replyWithFaqMenu(FaqCategory category) {
    _addBotMessage(
      text: category.title,
      cardType: ChatCardType.faqMenu,
      faqCategoryId: category.id,
    );
  }

  void _replyWithLockedGuide(FaqEntry entry) {
    _addBotMessage(
      text: entry.intro,
      cardType: ChatCardType.lockedGuide,
      guideSteps: entry.steps,
      guideNote: entry.note,
      followUps: _relatedActions(entry),
    );
  }

  List<QuickAction> _relatedActions(FaqEntry entry) {
    switch (entry.categoryId) {
      case 'zoom':
        return const [
          QuickAction(
            id: 'rel_live',
            label: 'Cek sinyal sekarang',
            query: 'Apakah WiFi saya sekarang cukup untuk Zoom?',
            icon: Icons.videocam_rounded,
            color: Color(0xFF0F766E),
          ),
          QuickAction(
            id: 'rel_std',
            label: 'Lihat ambang Zoom',
            query: 'Berapa standar kecepatan dan ping untuk Zoom?',
            icon: Icons.speed_rounded,
            color: Color(0xFF0369A1),
          ),
        ];
      case 'tempat':
        return const [
          QuickAction(
            id: 'rel_best',
            label: 'Tempat dengan skor tertinggi',
            query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
            icon: Icons.place_rounded,
            color: Color(0xFFB45309),
          ),
          QuickAction(
            id: 'rel_bad',
            label: 'Tempat yang sebaiknya dihindari',
            query: 'Tempat mana yang sebaiknya saya hindari untuk Zoom?',
            icon: Icons.do_not_disturb_on_rounded,
            color: Color(0xFFB91C1C),
          ),
        ];
      case 'kendala':
        return const [
          QuickAction(
            id: 'rel_ssid',
            label: 'Perbaiki SSID yang kosong',
            query: 'Mengapa nama WiFi atau RSSI tidak muncul?',
            icon: Icons.wifi_find_rounded,
            color: Color(0xFFB91C1C),
          ),
          QuickAction(
            id: 'rel_live',
            label: 'Cek lagi setelah perbaikan',
            query: 'Cek koneksi WiFi saya sekarang',
            icon: Icons.bolt_rounded,
            color: Color(0xFF0284C7),
          ),
        ];
      default:
        return const [
          QuickAction(
            id: 'rel_steps',
            label: 'Langkah survei',
            query: 'Bagaimana langkah survei dari awal sampai tersimpan?',
            icon: Icons.fact_check_rounded,
            color: Color(0xFF6D28D9),
          ),
          QuickAction(
            id: 'rel_score',
            label: 'Cara baca skor',
            query: 'Bagaimana cara membaca skor rekomendasi?',
            icon: Icons.speed_rounded,
            color: Color(0xFF0369A1),
          ),
        ];
    }
  }

  Future<void> _handleLiveDiagnosticFlow() async {
    setState(() => _isCheckingLive = true);
    NetworkSnapshot snapshot = _activeSnapshot;

    if (widget.onRunQuickDiagnostic != null) {
      try {
        snapshot = await widget.onRunQuickDiagnostic!();
        _latestLiveSnapshot = snapshot;
      } catch (_) {
        // Pertahankan snapshot terakhir bila tes gagal
      }
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    if (!mounted) return;
    setState(() => _isCheckingLive = false);

    final readiness = snapshot.evaluateZoomReadiness();
    final measured = _monitorSentence(snapshot);
    final String summary;
    switch (readiness) {
      case ZoomReadiness.ready:
        summary =
            'Koneksi ini cukup untuk Zoom dengan kamera. $measured. Sinyal -67 dBm atau lebih kuat, jeda di bawah 55 ms, unduh minimal 5 Mbps, dan unggah minimal 3 Mbps.';
      case ZoomReadiness.fair:
        summary =
            'Koneksi ini cukup untuk menyimak Zoom, tetapi belum longgar untuk kamera terus-menerus. $measured. Kalau rapatnya presentasi, pindah ke tempat dengan unggah yang lebih tinggi.';
      case ZoomReadiness.poor:
        summary =
            'Koneksi ini belum aman untuk Zoom penting. $measured. Sinyal di bawah -80 dBm, jeda di atas 110 ms, unduh di bawah 3 Mbps, atau unggah di bawah 1,5 Mbps tergolong lemah.';
      case ZoomReadiness.unknown:
        summary =
            'Hasil pengukuran belum lengkap, jadi status Zoom belum bisa ditentukan. $measured. Sambungkan ke WiFi kampus, izinkan akses lokasi, lalu ukur lagi.';
    }

    _addBotMessage(
      text: summary,
      cardType: ChatCardType.liveDiagnostic,
      diagnosticSnapshot: snapshot,
      followUps: [
        if (readiness == ZoomReadiness.poor ||
            readiness == ZoomReadiness.unknown)
          const QuickAction(
            id: 'diag_fix',
            label: 'Cara Munculkan SSID/RSSI',
            query: 'Mengapa nama WiFi atau RSSI tidak muncul?',
            icon: Icons.wifi_find_rounded,
            color: Color(0xFFDC2626),
          ),
        const QuickAction(
          id: 'diag_spot',
          label: 'Cari Spot Lebih Baik',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFFD97706),
        ),
        const QuickAction(
          id: 'diag_std',
          label: 'Bandingkan Standar Zoom',
          query: 'Berapa standar kecepatan dan ping untuk Zoom?',
          icon: Icons.speed_rounded,
          color: Color(0xFF059669),
        ),
      ],
    );
  }

  void _replyWithRecommendations() {
    final hasUserData = widget.locationStats.isNotEmpty;
    final text = hasUserData
        ? 'Urutan dari survei yang sudah kamu simpan, ${widget.locationStats.length} lokasi. Peringkat berubah kalau kamu menambah sampel.'
        : 'Belum ada survei lengkap, jadi saya belum bisa mengurutkan tempat dari pengukuranmu. Tiga lokasi di bawah hanya acuan suasana kampus. Ukur dulu supaya rekomendasinya benar-benar dari datamu.';

    _addBotMessage(
      text: text,
      cardType: ChatCardType.spotRecommendation,
      followUps: const [
        QuickAction(
          id: 'rec_stats',
          label: 'Cek Statistik Survei Saya',
          query: 'Lihat ringkasan data survei saya',
          icon: Icons.analytics_rounded,
          color: Color(0xFF4F46E5),
        ),
        QuickAction(
          id: 'rec_guide',
          label: 'Cara Tambah Survei',
          query: 'Bagaimana langkah survei dari awal sampai tersimpan?',
          icon: Icons.add_chart_rounded,
          color: Color(0xFF7C3AED),
        ),
      ],
    );
  }

  void _replyWithAvoidSpots() {
    final hasUserData = widget.locationStats.isNotEmpty;
    final text = hasUserData
        ? 'Ini lokasi dengan skor paling rendah di hasil monitormu. Untuk rapat yang tidak boleh putus, geser ke peringkat atas.'
        : 'Belum ada skor monitor untuk menandai tempat yang lemah. Tiga area ini secara suasana lebih sering kehilangan sinyal karena terbuka dan jauh dari access point. Angka aslinya baru ada setelah kamu mengukurnya.';
    _addBotMessage(
      text: text,
      cardType: ChatCardType.avoidSpots,
      followUps: const [
        QuickAction(
          id: 'avoid_best',
          label: 'Lihat tempat dengan skor tertinggi',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.place_rounded,
          color: Color(0xFFB45309),
        ),
        QuickAction(
          id: 'avoid_live',
          label: 'Cek tempat saya duduk sekarang',
          query: 'Apakah WiFi saya sekarang cukup untuk Zoom?',
          icon: Icons.videocam_rounded,
          color: Color(0xFF0F766E),
        ),
      ],
    );
  }

  void _replyWithMyStats() {
    final surveyedCount = widget.locationStats.length;
    final totalSpots = widget.campusLocations.length;
    final text = surveyedCount == 0
        ? 'Database survei kamu masih kosong (0/$totalSpots lokasi). Yuk ukur minimal 1 lokasi di tab Survei agar AI bisa menghitung skor tempat terbaik khusus datamu!'
        : 'Ringkasan progres survei kamu: $surveyedCount dari $totalSpots lokasi kampus sudah memiliki data terukur.';

    _addBotMessage(
      text: text,
      cardType: ChatCardType.myStats,
      followUps: const [
        QuickAction(
          id: 'st_best',
          label: 'Lihat Spot Terbaik',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFFD97706),
        ),
        QuickAction(
          id: 'st_live',
          label: 'Cek Koneksi Sekarang',
          query: 'Cek koneksi WiFi saya sekarang',
          icon: Icons.bolt_rounded,
          color: Color(0xFF0284C7),
        ),
      ],
    );
  }

  void _replyWithStandards() {
    final snap = _activeSnapshot;
    final compared = (snap.pingMs != null || snap.rssi != null)
        ? ' Kondisi saat ini: ${_monitorSentence(snap)}.'
        : ' Belum ada data sinyal. Cek koneksi sekarang atau ukur di tab Survei.';
    _addBotMessage(
      text:
          'Zoom yang nyaman butuh jeda kecil, unggah yang cukup untuk kamera, dan sinyal yang tidak jatuh di bawah -67 dBm.$compared',
      cardType: ChatCardType.zoomStandards,
      followUps: const [
        QuickAction(
          id: 'std_live',
          label: 'Uji Koneksi Saya Sekarang',
          query: 'Cek koneksi WiFi saya sekarang',
          icon: Icons.bolt_rounded,
          color: Color(0xFF0284C7),
        ),
        QuickAction(
          id: 'std_spot',
          label: 'Spot yang Memenuhi Standar',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.star_rounded,
          color: Color(0xFFD97706),
        ),
      ],
    );
  }

  void _replyWithTroubleshoot() {
    _addBotMessage(
      text:
          'Di Android 10 ke atas, nama WiFi (SSID) dan kekuatan sinyal (RSSI) disembunyikan sistem kecuali Izin Lokasi dan GPS dalam kondisi aktif.',
      cardType: ChatCardType.troubleshootSsid,
      followUps: const [
        QuickAction(
          id: 'tr_live',
          label: 'Tes Baca WiFi Lagi',
          query: 'Cek koneksi WiFi saya sekarang',
          icon: Icons.refresh_rounded,
          color: Color(0xFF0284C7),
        ),
        QuickAction(
          id: 'tr_guide',
          label: 'Panduan Survei',
          query: 'Bagaimana langkah survei dari awal sampai tersimpan?',
          icon: Icons.add_chart_rounded,
          color: Color(0xFF7C3AED),
        ),
      ],
    );
  }

  void _replyWithSurveyGuide() {
    _addBotMessage(
      text:
          'Survei sangat cepat dilakukan (sekitar 10–15 detik). Untuk akurasi tinggi, lakukan 2–3 kali di jam berbeda (pagi, siang saat padat, dan sore).',
      cardType: ChatCardType.surveyGuide,
      followUps: const [
        QuickAction(
          id: 'sg_std',
          label: 'Lihat Standar Skor Zoom',
          query: 'Berapa standar kecepatan dan ping untuk Zoom?',
          icon: Icons.speed_rounded,
          color: Color(0xFF059669),
        ),
        QuickAction(
          id: 'sg_stats',
          label: 'Cek Data Survei Saya',
          query: 'Lihat ringkasan data survei saya',
          icon: Icons.analytics_rounded,
          color: Color(0xFF4F46E5),
        ),
      ],
    );
  }

  void _replyWithLocationDetail(String location) {
    final existing =
        widget.locationStats.where((s) => s.location == location).toList();
    final hasData = existing.isNotEmpty;
    final text = hasData
        ? 'Untuk $location, angka di bawah diambil dari surveimu. ${_locationVerdict(existing.first)} Suasana ruangan hanya pelengkap, bukan pengganti skor.'
        : '$location belum punya sampel lengkap. Ciri tempat di bawah hanya gambaran suasana. Ukur dulu supaya saya bisa membandingkannya dengan lokasi lain.';

    _addBotMessage(
      text: text,
      cardType: ChatCardType.locationDetail,
      targetLocation: location,
      followUps: const [
        QuickAction(
          id: 'loc_best',
          label: 'Bandingkan Spot Terbaik',
          query: 'Lokasi mana yang paling direkomendasikan untuk Zoom?',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFFD97706),
        ),
        QuickAction(
          id: 'loc_live',
          label: 'Cek Sinyal Saat Ini',
          query: 'Cek koneksi WiFi saya sekarang',
          icon: Icons.bolt_rounded,
          color: Color(0xFF0284C7),
        ),
      ],
    );
  }

  String _locationVerdict(LocationSurveyStat stat) {
    final ping = stat.avgPing;
    final up = stat.avgUpload;
    if ((ping != null && ping > 110) || (up != null && up < 1.5)) {
      return 'Rata-rata ini belum aman untuk Zoom penting.';
    }
    if (ping != null && ping < 55 && up != null && up >= 3) {
      return 'Rata-rata ini masuk ambang yang nyaman untuk kamera.';
    }
    if (stat.sampleCount > 0 && stat.avgScore > 0) {
      return 'Rata-rata ini cukup untuk menyimak. Untuk presentasi, cek lagi unggah di jam rapat.';
    }
    return 'Sampelnya belum lengkap, jadi skor belum bisa dipakai.';
  }

  String _monitorSentence(NetworkSnapshot snapshot) {
    final bits = <String>[];
    bits.add(
        snapshot.hasWifi ? 'WiFi ${snapshot.ssid}' : 'nama WiFi belum terbaca');
    if (snapshot.rssi != null) {
      bits.add(
          'sinyal ${snapshot.rssi} dBm (${snapshot.signalQualityLabel.toLowerCase()})');
    }
    if (snapshot.pingMs != null) {
      bits.add('jeda ${snapshot.pingMs!.toStringAsFixed(0)} ms');
    }
    if (snapshot.downloadMbps != null || snapshot.uploadMbps != null) {
      final down = snapshot.downloadMbps?.toStringAsFixed(1) ?? '-';
      final up = snapshot.uploadMbps?.toStringAsFixed(1) ?? '-';
      bits.add('unduh $down Mbps dan unggah $up Mbps');
    }
    return bits.join(', ');
  }

  void _addBotMessage({
    required String text,
    ChatCardType cardType = ChatCardType.none,
    NetworkSnapshot? diagnosticSnapshot,
    String? targetLocation,
    List<QuickAction> followUps = const [],
    List<String> guideSteps = const [],
    String? guideNote,
    String? faqCategoryId,
  }) {
    setState(() {
      _isTyping = false;
      _messages.add(
        ChatMessage(
          id: _nextId(),
          text: text,
          isUser: false,
          timestamp: DateTime.now(),
          cardType: cardType,
          diagnosticSnapshot: diagnosticSnapshot,
          targetLocation: targetLocation,
          followUps: followUps,
          guideSteps: guideSteps,
          guideNote: guideNote,
          faqCategoryId: faqCategoryId,
        ),
      );
    });
    _scrollToBottom();
  }

  void _onQuickAction(QuickAction action) {
    if (action.id == 'open_catalog' || action.query.isEmpty) {
      _openFaqCatalog();
      return;
    }
    _submitUserQuery(action.query);
  }

  bool _matchesAny(String text, List<String> keywords) {
    for (final k in keywords) {
      if (text.contains(k)) return true;
    }
    return false;
  }

  String? _matchCampusLocation(String q) {
    for (final loc in widget.campusLocations) {
      if (q.contains(loc.toLowerCase())) return loc;
    }
    const aliases = <String, String>{
      'perpus': 'Perpustakaan',
      'library': 'Perpustakaan',
      'lantai 8': 'Lantai 8 Gedung A',
      'lt 8': 'Lantai 8 Gedung A',
      'lobby': 'Lobby Gedung A',
      'lobi': 'Lobby Gedung A',
      'corner': 'Esa Corner',
      'teknik': 'Gedung Teknik',
      'kantin': 'Kantin',
      'masjid': 'Belakang masjid',
      'klinik': 'Parkiran sebelah klinik',
      'pintu belakang': 'Pintu belakang Universitas Esa Unggul',
      'ballroom': 'Ballroom',
      'lapangan': 'Lapangan',
      'gedung c': 'Gedung C',
      'gedung e': 'Gedung E',
      'danau': 'Danau jauh',
      'parkiran depan': 'Parkiran depan',
      'parkiran': 'Parkiran depan',
    };
    for (final entry in aliases.entries) {
      if (q.contains(entry.key) &&
          widget.campusLocations.contains(entry.value)) {
        return entry.value;
      }
    }
    return null;
  }

  void _resetChat() {
    setState(() {
      _isTyping = false;
      _isCheckingLive = false;
      _messages.clear();
      _addInitialBotGreeting();
    });
  }

  void _rateMessage(String id, bool helpful) {
    setState(() {
      final idx = _messages.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _messages[idx] = _messages[idx].copyWith(isHelpful: helpful);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          helpful
              ? 'Terima kasih! Senang jawaban ini membantu.'
              : 'Masukan dicatat. Coba ketik pertanyaan yang lebih spesifik ya!',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copyMessageText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Teks disalin ke clipboard.'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildPickerHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color startColor,
    required Color endColor,
    required VoidCallback onClose,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE1EDFF),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Tutup',
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _openLocationPicker() {
    final surveyedSet = widget.locationStats.map((e) => e.location).toSet();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        String filter = '';
        final screenSize = MediaQuery.sizeOf(ctx);
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final filtered = widget.campusLocations
                .where(
                    (loc) => loc.toLowerCase().contains(filter.toLowerCase()))
                .toList();
            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: SizedBox(
                width: (screenSize.width - 32).clamp(280.0, 380.0).toDouble(),
                height:
                    (screenSize.height * 0.72).clamp(300.0, 680.0).toDouble(),
                child: Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(26),
                  child: Column(
                    children: [
                      _buildPickerHeader(
                        title: 'Pilih lokasi kampus',
                        subtitle:
                            '${widget.campusLocations.length} lokasi tersedia',
                        icon: Icons.location_on_rounded,
                        startColor: const Color(0xFF145DA0),
                        endColor: const Color(0xFF0789A8),
                        onClose: () => Navigator.of(ctx).pop(),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                        child: TextField(
                          onChanged: (value) =>
                              setModalState(() => filter = value),
                          decoration: InputDecoration(
                            hintText: 'Cari lokasi...',
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 20),
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF2F6FC),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 13),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE2EAF4)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: Color(0xFF2684C7),
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_off_outlined,
                                      size: 34,
                                      color: Color(0xFF94A3B8),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Lokasi tidak ditemukan',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 2, 12, 12),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, index) {
                                  final loc = filtered[index];
                                  final hasSurvey = surveyedSet.contains(loc);
                                  final insight = _campusInsights[loc];
                                  final color = hasSurvey
                                      ? const Color(0xFF16845B)
                                      : const Color(0xFF3977B8);
                                  return Material(
                                    color: hasSurvey
                                        ? const Color(0xFFF3FBF7)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        Navigator.of(ctx).pop();
                                        _submitUserQuery(
                                            'Cek kondisi WiFi di $loc');
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: hasSurvey
                                                ? const Color(0xFFCDEBDD)
                                                : const Color(0xFFE4EAF2),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                color: color.withValues(
                                                    alpha: 0.11),
                                                borderRadius:
                                                    BorderRadius.circular(13),
                                              ),
                                              child: Icon(
                                                insight?.icon ??
                                                    Icons.location_on_rounded,
                                                color: color,
                                                size: 21,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    loc,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Color(0xFF172033),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    insight?.category ??
                                                        'Lokasi kampus',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 10.5,
                                                      color: Color(0xFF68778D),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: hasSurvey
                                                    ? const Color(0xFFE4F6EC)
                                                    : const Color(0xFFF0F4FA),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                hasSurvey
                                                    ? 'Ada data'
                                                    : 'Belum ukur',
                                                style: TextStyle(
                                                  color: hasSurvey
                                                      ? const Color(0xFF16845B)
                                                      : const Color(0xFF64748B),
                                                  fontSize: 9.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 14,
                                              color: color,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openFaqCatalog() {
    const categoryLabels = <String, String>{
      'app': 'Aplikasi',
      'zoom': 'Zoom',
      'tempat': 'Lokasi',
      'survei': 'Survei',
      'kendala': 'Kendala',
      'angka': 'Angka',
    };
    showDialog<void>(
      context: context,
      builder: (ctx) {
        String filter = '';
        String? categoryId;
        final screenSize = MediaQuery.sizeOf(ctx);
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final visible = faqCatalog.where((entry) {
              final inCategory =
                  categoryId == null || entry.categoryId == categoryId;
              final query = filter.trim().toLowerCase();
              final matches = query.isEmpty ||
                  entry.question.toLowerCase().contains(query) ||
                  entry.intro.toLowerCase().contains(query);
              return inCategory && matches;
            }).toList();
            return Dialog(
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: SizedBox(
                width: (screenSize.width - 32).clamp(280.0, 380.0).toDouble(),
                height:
                    (screenSize.height * 0.72).clamp(300.0, 680.0).toDouble(),
                child: Material(
                  color: Colors.white,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(26),
                  child: Column(
                    children: [
                      _buildPickerHeader(
                        title: 'Semua pertanyaan',
                        subtitle: 'Cari panduan berdasarkan topik',
                        icon: Icons.menu_book_rounded,
                        startColor: const Color(0xFF5146A8),
                        endColor: const Color(0xFF7C4DBA),
                        onClose: () => Navigator.of(ctx).pop(),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        child: TextField(
                          onChanged: (value) =>
                              setModalState(() => filter = value),
                          decoration: InputDecoration(
                            hintText: 'Cari pertanyaan...',
                            prefixIcon:
                                const Icon(Icons.search_rounded, size: 20),
                            isDense: true,
                            filled: true,
                            fillColor: const Color(0xFFF5F3FC),
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 13),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE9E3F6)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: const BorderSide(
                                color: Color(0xFF7556C8),
                                width: 1.4,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            FilterChip(
                              label: const Text('Semua'),
                              selected: categoryId == null,
                              selectedColor: const Color(0xFFE9E3F6),
                              backgroundColor: const Color(0xFFF7F6FA),
                              showCheckmark: false,
                              visualDensity: VisualDensity.compact,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onSelected: (_) =>
                                  setModalState(() => categoryId = null),
                            ),
                            for (final category in faqCategories)
                              FilterChip(
                                label: Text(categoryLabels[category.id]!),
                                selected: categoryId == category.id,
                                selectedColor: category.color.withValues(
                                  alpha: 0.14,
                                ),
                                backgroundColor: const Color(0xFFF7F6FA),
                                showCheckmark: false,
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onSelected: (_) => setModalState(() {
                                  categoryId = categoryId == category.id
                                      ? null
                                      : category.id;
                                }),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: visible.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 34,
                                      color: Color(0xFF9A8AB7),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Pertanyaan tidak ditemukan',
                                      style: TextStyle(
                                        color: Color(0xFF716580),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 2, 12, 12),
                                itemCount: visible.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, index) {
                                  final entry = visible[index];
                                  final category = faqCategories.firstWhere(
                                    (item) => item.id == entry.categoryId,
                                  );
                                  return Material(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () {
                                        Navigator.of(ctx).pop();
                                        _submitUserQuery(entry.question);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: const Color(0xFFE8E6EF),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 38,
                                              height: 38,
                                              decoration: BoxDecoration(
                                                color:
                                                    category.color.withValues(
                                                  alpha: 0.12,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(
                                                category.icon,
                                                color: category.color,
                                                size: 19,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    categoryLabels[
                                                        category.id]!,
                                                    style: TextStyle(
                                                      color: category.color,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    entry.question,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 12.5,
                                                      height: 1.25,
                                                      color: Color(0xFF202638),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 13,
                                              color: Color(0xFF9A93AA),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEAF3FF), Color(0xFFF1EDFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          _buildLiveStatusStrip(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isTyping && index == _messages.length) {
                  return _buildTypingBubble();
                }
                final msg = _messages[index];
                final isLatestBot =
                    !msg.isUser && index == _messages.length - 1;
                return _AnimatedMessageWrapper(
                  key: ValueKey(msg.id),
                  child: _buildMessageItem(msg, showFollowUps: isLatestBot),
                );
              },
            ),
          ),
          _buildBottomComposer(),
        ],
      ),
    );

    if (widget.isEmbedded) {
      return bodyContent;
    }

    return Scaffold(
      backgroundColor: _canvasBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 12,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [_deepBlue, _skyBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tanya Kami',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  'Bantu cek WiFi untuk Zoom',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pilih Lokasi Kampus',
            icon: const Icon(Icons.location_on_outlined),
            onPressed: _openLocationPicker,
          ),
          IconButton(
            tooltip: 'Mulai Ulang Chat',
            icon: const Icon(Icons.restart_alt_rounded),
            onPressed: _resetChat,
          ),
        ],
      ),
      body: SafeArea(child: bodyContent),
    );
  }

  Widget _buildLiveStatusStrip() {
    final snap = _activeSnapshot;
    final readiness = snap.evaluateZoomReadiness();
    final Color statusColor;
    final String statusText;

    final String statusTitle;
    if (_isCheckingLive) {
      statusColor = _skyBlue;
      statusTitle = 'Mengukur';
      statusText = 'Membaca koneksi WiFi';
    } else if (snap.hasWifi) {
      statusColor = readiness == ZoomReadiness.poor
          ? const Color(0xFFEF4444)
          : readiness == ZoomReadiness.ready
              ? const Color(0xFF10B981)
              : const Color(0xFFF59E0B);
      statusTitle = switch (readiness) {
        ZoomReadiness.ready => 'Siap Zoom',
        ZoomReadiness.fair => 'Cukup',
        ZoomReadiness.poor => 'Kurang stabil',
        ZoomReadiness.unknown => 'Perlu cek',
      };
      final metrics = <String>[
        if (snap.rssi != null) '${snap.rssi} dBm',
        if (snap.pingMs != null) '${snap.pingMs!.toStringAsFixed(0)} ms',
      ];
      statusText = [
        snap.ssid,
        if (metrics.isNotEmpty) metrics.join(' · '),
      ].join(' · ');
    } else {
      statusColor = const Color(0xFF64748B);
      statusTitle = 'Belum terhubung';
      statusText = 'Sambungkan WiFi kampus';
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_deepBlue, Color(0xFF155E9A), Color(0xFF0E7490)],
          begin: Alignment.centerLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _deepBlue.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          FadeTransition(
            opacity:
                Tween<double>(begin: 0.45, end: 1.0).animate(_pulseController),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  style: const TextStyle(
                    color: Color(0xFFC7E9FF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (widget.isEmbedded) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Reset percakapan',
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              onPressed: _resetChat,
              icon: const Icon(
                Icons.restart_alt_rounded,
                color: Colors.white,
                size: 19,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _botAvatar(),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _typingDotController,
                  builder: (_, __) {
                    return Row(
                      children: List.generate(3, (i) {
                        final phase =
                            (_typingDotController.value + i * 0.25) % 1.0;
                        final scale =
                            0.65 + 0.5 * (1 - (phase - 0.5).abs() * 2);
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2.5),
                          width: 7 * scale,
                          height: 7 * scale,
                          decoration: const BoxDecoration(
                            color: _primaryBlue,
                            shape: BoxShape.circle,
                          ),
                        );
                      }),
                    );
                  },
                ),
                const SizedBox(width: 8),
                Text(
                  _isCheckingLive ? 'Mendiagnosis WiFi...' : 'Mengetik...',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _botAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_deepBlue, _skyBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: 16,
      ),
    );
  }

  Widget _buildMessageItem(ChatMessage msg, {bool showFollowUps = false}) {
    if (!msg.isUser && msg.cardType == ChatCardType.welcomeOverview) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: _buildWelcomeCard(),
      );
    }

    final isUser = msg.isUser;
    final timeStr =
        '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment:
                isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            children: [
              if (!isUser) ...[
                _botAvatar(),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Column(
                  crossAxisAlignment: isUser
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: isUser
                            ? const LinearGradient(
                                colors: [_primaryBlue, _skyBlue],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isUser ? null : Colors.white,
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(18),
                          topRight: const Radius.circular(18),
                          bottomLeft: isUser
                              ? const Radius.circular(18)
                              : const Radius.circular(4),
                          bottomRight: isUser
                              ? const Radius.circular(4)
                              : const Radius.circular(18),
                        ),
                        border: isUser
                            ? null
                            : Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg.text,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: isUser
                                  ? Colors.white
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                          if (!isUser && msg.cardType != ChatCardType.none) ...[
                            const SizedBox(height: 12),
                            _buildInteractiveCard(msg),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeStr,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                        if (!isUser) ...[
                          const SizedBox(width: 8),
                          _MiniIconAction(
                            icon: Icons.copy_rounded,
                            tooltip: 'Salin',
                            onTap: () => _copyMessageText(msg.text),
                          ),
                          const SizedBox(width: 4),
                          _MiniIconAction(
                            icon: msg.isHelpful == true
                                ? Icons.thumb_up_rounded
                                : Icons.thumb_up_outlined,
                            tooltip: 'Membantu',
                            active: msg.isHelpful == true,
                            activeColor: const Color(0xFF10B981),
                            onTap: () => _rateMessage(msg.id, true),
                          ),
                          const SizedBox(width: 2),
                          _MiniIconAction(
                            icon: msg.isHelpful == false
                                ? Icons.thumb_down_rounded
                                : Icons.thumb_down_outlined,
                            tooltip: 'Kurang pas',
                            active: msg.isHelpful == false,
                            activeColor: const Color(0xFFEF4444),
                            onTap: () => _rateMessage(msg.id, false),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (isUser) ...[
                const SizedBox(width: 8),
                const CircleAvatar(
                  radius: 15,
                  backgroundColor: Color(0xFF0F4C81),
                  child:
                      Icon(Icons.person_rounded, color: Colors.white, size: 17),
                ),
              ],
            ],
          ),
          if (!isUser && showFollowUps && msg.followUps.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: Wrap(
                spacing: 7,
                runSpacing: 7,
                children: msg.followUps.map((action) {
                  return InkWell(
                    onTap: _isTyping ? null : () => _onQuickAction(action),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: action.color.withValues(alpha: 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: action.color.withValues(alpha: 0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(action.icon, size: 14, color: action.color),
                          const SizedBox(width: 5),
                          Text(
                            action.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: action.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractiveCard(ChatMessage msg) {
    switch (msg.cardType) {
      case ChatCardType.welcomeOverview:
        return _buildWelcomeCard();
      case ChatCardType.liveDiagnostic:
        return _buildLiveDiagnosticCard(
          msg.diagnosticSnapshot ?? _activeSnapshot,
        );
      case ChatCardType.spotRecommendation:
        return _buildSpotRecommendationCard();
      case ChatCardType.avoidSpots:
        return _buildAvoidSpotsCard();
      case ChatCardType.zoomStandards:
        return _buildZoomStandardsCard();
      case ChatCardType.troubleshootSsid:
        return _buildTroubleshootCard();
      case ChatCardType.surveyGuide:
        return _buildSurveyGuideCard();
      case ChatCardType.locationDetail:
        return _buildLocationDetailCard(
          msg.targetLocation ?? widget.campusLocations.first,
        );
      case ChatCardType.myStats:
        return _buildMyStatsCard();
      case ChatCardType.lockedGuide:
        return _buildLockedGuideCard(msg.guideSteps, msg.guideNote);
      case ChatCardType.faqMenu:
        return _buildFaqMenuCard(msg.faqCategoryId);
      case ChatCardType.none:
        return const SizedBox.shrink();
    }
  }

  Widget _buildWelcomeCard() {
    const frequent = <(String, String, IconData, Color)>[
      (
        'Cek WiFi sekarang',
        'Cek koneksi WiFi saya sekarang',
        Icons.bolt_rounded,
        Color(0xFF0284C7),
      ),
      (
        'Cari spot terbaik',
        'Lokasi mana yang paling direkomendasikan untuk Zoom?',
        Icons.emoji_events_rounded,
        Color(0xFFD97706),
      ),
      (
        'Cara survei',
        'Bagaimana langkah survei dari awal sampai tersimpan?',
        Icons.fact_check_rounded,
        Color(0xFF6D28D9),
      ),
      (
        'WiFi tidak muncul',
        'Mengapa nama WiFi atau RSSI tidak muncul?',
        Icons.wifi_off_rounded,
        Color(0xFF0F766E),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10, left: 2),
          child: Text(
            'Pilih bantuan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFF334155),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: frequent.map((item) {
                final (label, question, icon, color) = item;
                return SizedBox(
                  width: cardWidth,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(17),
                      onTap:
                          _isTyping ? null : () => _submitUserQuery(question),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 78),
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: const Color(0xFFE1EAF5)),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.07),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Icon(icon, size: 18, color: color),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: color.withValues(alpha: 0.75),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildWelcomeAction(
                title: 'Pilih lokasi',
                subtitle: '15 lokasi kampus',
                icon: Icons.location_on_rounded,
                color: const Color(0xFF1677C8),
                onTap: _openLocationPicker,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildWelcomeAction(
                title: 'Semua pertanyaan',
                subtitle: 'Panduan & jawaban',
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF7556C8),
                onTap: _openFaqCatalog,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWelcomeAction({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _isTyping ? null : onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: color.withValues(alpha: 0.22)),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 19),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiveDiagnosticCard(NetworkSnapshot snap) {
    final readiness = snap.evaluateZoomReadiness();
    final Color badgeColor;
    final String badgeLabel;
    final IconData badgeIcon;

    switch (readiness) {
      case ZoomReadiness.ready:
        badgeColor = const Color(0xFF10B981);
        badgeLabel = 'Siap Zoom HD & Kamera';
        badgeIcon = Icons.check_circle_rounded;
      case ZoomReadiness.fair:
        badgeColor = const Color(0xFFF59E0B);
        badgeLabel = 'Cukup (Audio / Menyimak)';
        badgeIcon = Icons.info_rounded;
      case ZoomReadiness.poor:
        badgeColor = const Color(0xFFEF4444);
        badgeLabel = 'Kurang Stabil / Rawan Lag';
        badgeIcon = Icons.warning_rounded;
      case ZoomReadiness.unknown:
        badgeColor = const Color(0xFF64748B);
        badgeLabel = 'Perlu Pengukuran / Izin WiFi';
        badgeIcon = Icons.help_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wifi_rounded,
                  color: Colors.lightBlueAccent, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  snap.hasWifi ? snap.ssid : 'SSID tidak terbaca',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 12, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeLabel,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _darkMetricPill(
                  'Sinyal RSSI',
                  snap.rssi == null ? '-' : '${snap.rssi} dBm',
                  snap.signalQualityLabel,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _darkMetricPill(
                  'Jeda',
                  snap.pingMs == null
                      ? '-'
                      : '${snap.pingMs!.toStringAsFixed(0)} ms',
                  snap.pingMs == null
                      ? 'Belum dites'
                      : snap.pingMs! < 50
                          ? 'Sangat Cepat'
                          : snap.pingMs! <= 100
                              ? 'Cukup Baik'
                              : 'Tinggi',
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _darkMetricPill(
                  'Speed (D/U)',
                  snap.downloadMbps == null
                      ? '-'
                      : '${snap.downloadMbps!.toStringAsFixed(1)}/${snap.uploadMbps?.toStringAsFixed(1) ?? '-'}',
                  'Mbps',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isTyping
                      ? null
                      : () =>
                          _submitUserQuery('Cek koneksi WiFi saya sekarang'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side:
                        BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    textStyle: const TextStyle(
                        fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text('Tes Ulang'),
                ),
              ),
              if (widget.onNavigateTab != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => widget.onNavigateTab!(0),
                    style: FilledButton.styleFrom(
                      backgroundColor: _skyBlue,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      textStyle: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                    icon: const Icon(Icons.speed_rounded, size: 15),
                    label: const Text('Ukur Full'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _darkMetricPill(String label, String value, String sub) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 10),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                const TextStyle(color: Colors.lightBlueAccent, fontSize: 9.5),
          ),
        ],
      ),
    );
  }

  Widget _buildSpotRecommendationCard() {
    final stats = [...widget.locationStats]
      ..sort((a, b) => b.avgScore.compareTo(a.avgScore));

    final topStats = stats.take(3).toList();
    final fallbackSpots = [
      ('Perpustakaan', 'Latensi rendah (<40ms) & ruangan tenang (Lt. 2 & 3)'),
      (
        'Lantai 8 Gedung A',
        'AP tidak padat pengguna, upload & download stabil'
      ),
      ('Esa Corner', 'Banyak stopkontak, nyaman untuk kerja kelompok daring'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (topStats.isNotEmpty) ...[
          const Text(
            'Dari survei yang sudah kamu simpan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          ...topStats.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final s = entry.value;
            return _spotTile(
              medal: '$rank',
              title: s.location,
              subtitle:
                  'Skor ${s.avgScore.toStringAsFixed(1)}/100 • ${s.sampleCount} sampel'
                  '${s.avgPing != null ? ' • Ping ${s.avgPing!.toStringAsFixed(0)}ms' : ''}',
              onTap: () =>
                  _submitUserQuery('Cek kondisi WiFi di ${s.location}'),
            );
          }),
        ] else ...[
          const Text(
            'Belum ada hasil survei. Ini gambaran suasana tempat.',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          ...fallbackSpots.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final (loc, desc) = entry.value;
            return _spotTile(
              medal: '$rank',
              title: loc,
              subtitle: desc,
              onTap: () => _submitUserQuery('Cek kondisi WiFi di $loc'),
            );
          }),
        ],
        if (widget.onNavigateTab != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: () => widget.onNavigateTab!(stats.isNotEmpty ? 2 : 0),
              icon: Icon(
                stats.isNotEmpty
                    ? Icons.emoji_events_rounded
                    : Icons.radar_rounded,
                size: 16,
              ),
              label: Text(
                stats.isNotEmpty
                    ? 'Buka Tab Rekomendasi Lengkap'
                    : 'Mulai Survei Pertama Sekarang',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _spotTile({
    required String medal,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _isTyping ? null : onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: medal == '1'
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    medal,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: medal == '1'
                          ? const Color(0xFFB45309)
                          : const Color(0xFF334155),
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: Color(0xFF64748B),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvoidSpotsCard() {
    final stats = [...widget.locationStats]
      ..sort((a, b) => a.avgScore.compareTo(b.avgScore));
    final weakest = stats.take(3).toList();
    const fallback = [
      (
        'Danau jauh',
        'Jauh dari access point gedung, risiko putus lebih tinggi'
      ),
      ('Lapangan', 'Area terbuka, sinyal dari gedung sering jatuh'),
      ('Parkiran depan', 'Lebih cocok untuk pesan singkat daripada Zoom'),
    ];

    if (weakest.isEmpty) {
      return Column(
        children: [
          for (final spot in fallback)
            _spotTile(
              medal: '·',
              title: spot.$1,
              subtitle: spot.$2,
              onTap: () => _submitUserQuery('Cek kondisi WiFi di ${spot.$1}'),
            ),
        ],
      );
    }

    return Column(
      children: [
        for (final stat in weakest)
          _spotTile(
            medal: stat.avgScore < 50 ? '!' : '·',
            title: stat.location,
            subtitle:
                'Skor ${stat.avgScore.toStringAsFixed(1)}/100 • ${stat.sampleCount} sampel'
                '${stat.avgPing != null ? ' • ping ${stat.avgPing!.toStringAsFixed(0)} ms' : ''}',
            onTap: () =>
                _submitUserQuery('Cek kondisi WiFi di ${stat.location}'),
          ),
      ],
    );
  }

  Widget _buildLockedGuideCard(List<String> steps, String? note) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1FA),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1769AA),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    steps[i],
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (note != null && note.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFDE68A)),
            ),
            child: Text(
              note,
              style: const TextStyle(
                fontSize: 12,
                height: 1.35,
                color: Color(0xFF92400E),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFaqMenuCard(String? categoryId) {
    final entries =
        categoryId == null ? faqCatalog : faqsInCategory(categoryId);
    final category =
        faqCategories.where((item) => item.id == categoryId).toList();
    final color = category.isEmpty ? _primaryBlue : category.first.color;
    return Column(
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Material(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap:
                    _isTyping ? null : () => _submitUserQuery(entry.question),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 16,
                        color: color,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          entry.question,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F172A),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildZoomStandardsCard() {
    final rows = [
      (
        'Jeda koneksi',
        'Di bawah 55 ms',
        '55–110 ms cukup untuk menyimak. Di atas 110 ms rawan suara telat.',
        const Color(0xFF10B981),
        Icons.timer_outlined,
      ),
      (
        'Unduh',
        'Minimal 5 Mbps',
        'Di bawah 3 Mbps sudah saya tandai lemah untuk menerima video.',
        const Color(0xFF0284C7),
        Icons.download_rounded,
      ),
      (
        'Unggah',
        'Minimal 3 Mbps',
        'Di bawah 1,5 Mbps, matikan kamera. Angka ini yang menjaga wajahmu tidak pecah.',
        const Color(0xFF7C3AED),
        Icons.upload_rounded,
      ),
      (
        'Sinyal RSSI',
        '-67 dBm atau lebih kuat',
        '-80 sampai -67 sedang. Di bawah -80 dBm sebaiknya pindah tempat.',
        const Color(0xFFD97706),
        Icons.network_wifi_rounded,
      ),
    ];

    return Column(
      children: rows.map((r) {
        final (title, target, detail, color, icon) = r;
        return Container(
          margin: const EdgeInsets.only(bottom: 7),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: color.withValues(alpha: 0.14),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        target,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTroubleshootCard() {
    final steps = [
      'Buka Pengaturan HP ➔ Aplikasi ➔ NetMonitor.',
      'Masuk menu Izin / Permissions ➔ Izinkan Lokasi saat aplikasi digunakan.',
      'Aktifkan GPS / Lokasi di Quick Settings HP.',
      'Tekan tombol Refresh WiFi di bawah untuk membaca ulang SSID & RSSI.',
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: const Color(0xFFDC2626),
                      child: Text(
                        '${e.key + 1}',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.value,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                if (widget.onRefreshWifi != null) {
                  await widget.onRefreshWifi!();
                }
                if (mounted) {
                  await _submitUserQuery('Cek koneksi WiFi saya sekarang');
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text(
                'Refresh & Cek WiFi Sekarang',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurveyGuideCard() {
    final steps = [
      ('1. Pilih Lokasi', 'Tentukan 1 dari 15 lokasi kampus di tab Survei.'),
      (
        '2. Pastikan WiFi Kampus',
        'Pastikan tersambung ke WiFi Esa Unggul (bukan paket data).'
      ),
      (
        '3. Mulai Pengukuran',
        'Tekan tombol biru & tunggu tes Ping, Download, Upload selesai.'
      ),
      (
        '4. Tambah Catatan & Simpan',
        'Catat kondisi ruangan, misalnya ramai atau ada colokan, lalu simpan.'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...steps.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Color(0xFF7C3AED),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF334155),
                        ),
                        children: [
                          TextSpan(
                            text: '${s.$1}: ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(text: s.$2),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F3FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Waktu sampel yang paling berguna: pagi 08.30–10.00, siang 11.30–13.30, dan sore 16.00–18.00.',
            style: TextStyle(fontSize: 11.5, color: Color(0xFF5B21B6)),
          ),
        ),
        if (widget.onNavigateTab != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => widget.onNavigateTab!(0),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
              ),
              icon: const Icon(Icons.radar_rounded, size: 16),
              label: const Text(
                'Buka Tab Survei Sekarang',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocationDetailCard(String location) {
    final insight = _campusInsights[location];
    final matches =
        widget.locationStats.where((s) => s.location == location).toList();
    final stat = matches.isNotEmpty ? matches.first : null;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFE0F2FE),
                child: Icon(
                  insight?.icon ?? Icons.location_on_rounded,
                  size: 18,
                  color: _primaryBlue,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      insight?.category ?? 'Lokasi Kampus Esa Unggul',
                      style: const TextStyle(
                        fontSize: 11,
                        color: _primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (stat != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${stat.sampleCount} sampel · skor ${stat.avgScore.toStringAsFixed(1)}/100',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ping: ${stat.avgPing?.toStringAsFixed(1) ?? '-'} ms  •  '
                    'Down: ${stat.avgDownload?.toStringAsFixed(1) ?? '-'} Mbps  •  '
                    'Up: ${stat.avgUpload?.toStringAsFixed(1) ?? '-'} Mbps',
                    style:
                        const TextStyle(fontSize: 11, color: Color(0xFF334155)),
                  ),
                  if (stat.latestNote != null &&
                      stat.latestNote!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Catatan terbaru: "${stat.latestNote}"',
                      style: const TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (insight != null) ...[
            Text(
              '• Suasana: ${insight.environment}',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 3),
            Text(
              '• Tips Zoom: ${insight.tip}',
              style: const TextStyle(fontSize: 11.5, color: Color(0xFF334155)),
            ),
          ],
          if (widget.onNavigateTab != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    widget.onNavigateTab!(0, selectedLocation: location),
                style: FilledButton.styleFrom(backgroundColor: _primaryBlue),
                icon: const Icon(Icons.radar_rounded, size: 16),
                label: Text(
                  'Survei di $location',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMyStatsCard() {
    final stats = [...widget.locationStats]
      ..sort((a, b) => b.avgScore.compareTo(a.avgScore));
    final totalSamples = stats.fold<int>(0, (sum, s) => sum + s.sampleCount);
    final progress = widget.campusLocations.isEmpty
        ? 0.0
        : (stats.length / widget.campusLocations.length).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC7D2FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Cakupan Survei Kampus',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF312E81),
                ),
              ),
              Text(
                '${stats.length}/${widget.campusLocations.length} Lokasi ($totalSamples tes)',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4F46E5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
            ),
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Tertinggi: ${stats.first.location} (${stats.first.avgScore.toStringAsFixed(1)}/100)',
              style: const TextStyle(fontSize: 12, color: Color(0xFF1E293B)),
            ),
            if (stats.length > 1)
              Text(
                'Terendah: ${stats.last.location} (${stats.last.avgScore.toStringAsFixed(1)}/100)',
                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
              ),
          ],
          if (widget.onNavigateTab != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => widget.onNavigateTab!(1),
                    child: const Text('Lihat Riwayat',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => widget.onNavigateTab!(0),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                    ),
                    child: const Text('Survei Baru',
                        style: TextStyle(fontSize: 11.5)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomComposer() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _inputController,
                  focusNode: _inputFocusNode,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (val) => _submitUserQuery(val),
                  minLines: 1,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13.5),
                  decoration: const InputDecoration(
                    hintText: 'Tanya WiFi atau lokasi...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: (_hasInputText && !_isTyping)
                    ? const LinearGradient(
                        colors: [_primaryBlue, _skyBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: (_hasInputText && !_isTyping)
                    ? null
                    : const Color(0xFFE2E8F0),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                tooltip: 'Kirim pesan',
                onPressed: (_hasInputText && !_isTyping)
                    ? () => _submitUserQuery(_inputController.text)
                    : null,
                icon: Icon(
                  Icons.send_rounded,
                  size: 20,
                  color: (_hasInputText && !_isTyping)
                      ? Colors.white
                      : const Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;
  final Color? activeColor;

  const _MiniIconAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(
            icon,
            size: 14,
            color: active
                ? (activeColor ?? const Color(0xFF1769AA))
                : const Color(0xFF94A3B8),
          ),
        ),
      ),
    );
  }
}

class _AnimatedMessageWrapper extends StatelessWidget {
  final Widget child;

  const _AnimatedMessageWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
