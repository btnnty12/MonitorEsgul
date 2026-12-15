import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:sqflite/sqflite.dart';
import 'chatbot_screen.dart';
import 'network_probe.dart';
import 'heatmap_page.dart';
import 'zoom_mode_page.dart';

const campusLocations = <String>[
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

const wifiChannel = MethodChannel('netmonitor/wifi');

Future<Map<String, dynamic>> readWifi() async {
  if (kIsWeb) {
    return {
      'ssid': 'EsaUnggul-Campus',
      'rssi': -56,
      'ip': '127.0.0.1',
    };
  }
  try {
    final result = await wifiChannel.invokeMapMethod<String, dynamic>('getWifiInfo');
    return result ?? {'ssid': 'Tidak tersedia', 'rssi': null, 'ip': '-'};
  } on PlatformException {
    return {'ssid': 'Tidak tersedia', 'rssi': null, 'ip': '-'};
  }
}

String fmt(double? value, {String suffix = '', int digits = 1}) =>
    value == null ? 'Gagal / tidak tersedia' : '${value.toStringAsFixed(digits)}$suffix';

class SurveyRecord {
  final int? id;
  final String location;
  final String timestamp;
  final String ssid;
  final int? rssi;
  final String ip;
  final double? ping;
  final double? download;
  final double? upload;
  final String note;

  const SurveyRecord({
    this.id,
    required this.location,
    required this.timestamp,
    required this.ssid,
    required this.rssi,
    required this.ip,
    required this.ping,
    required this.download,
    required this.upload,
    required this.note,
  });

  Map<String, Object?> toMap() => {
    'location': location, 'timestamp': timestamp, 'ssid': ssid,
    'rssi': rssi, 'ip': ip, 'ping': ping, 'download': download,
    'upload': upload, 'note': note,
  };

  factory SurveyRecord.fromMap(Map<String, Object?> map) => SurveyRecord(
    id: map['id'] as int?,
    location: map['location'] as String,
    timestamp: map['timestamp'] as String,
    ssid: map['ssid'] as String,
    rssi: map['rssi'] as int?,
    ip: map['ip'] as String,
    ping: (map['ping'] as num?)?.toDouble(),
    download: (map['download'] as num?)?.toDouble(),
    upload: (map['upload'] as num?)?.toDouble(),
    note: map['note'] as String? ?? '',
  );
}

// Skor heuristik untuk membantu perbandingan, bukan sertifikasi kualitas Zoom.
double? surveyScore(SurveyRecord r) {
  if (r.ping == null || r.download == null || r.upload == null) return null;
  final pingScore = (100 - (r.ping! / 2)).clamp(0, 100).toDouble();
  final downScore = (r.download! * 2).clamp(0, 100).toDouble();
  final upScore = (r.upload! * 5).clamp(0, 100).toDouble();
  return pingScore * .35 + downScore * .30 + upScore * .35;
}

class SurveyDb {
  SurveyDb._();
  static final SurveyDb instance = SurveyDb._();
  Database? _db;
  int _webSeq = 4;
  final List<SurveyRecord> _webStore = [
    SurveyRecord(
      id: 3,
      location: 'Lapangan',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
      ssid: 'EsaUnggul-Campus',
      rssi: -84,
      ip: '127.0.0.1',
      ping: 132,
      download: 3.4,
      upload: 0.8,
      note: 'Terbuka dan bising',
    ),
    SurveyRecord(
      id: 2,
      location: 'Perpustakaan',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      ssid: 'EsaUnggul-Campus',
      rssi: -52,
      ip: '127.0.0.1',
      ping: 24.5,
      download: 34.2,
      upload: 15.8,
      note: 'Tenang, sinyal stabil',
    ),
    SurveyRecord(
      id: 1,
      location: 'Esa Corner',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
      ssid: 'EsaUnggul-Campus',
      rssi: -63,
      ip: '127.0.0.1',
      ping: 38.0,
      download: 22.0,
      upload: 10.4,
      note: 'Banyak stopkontak',
    ),
  ];

  Future<Database> get db async {
    if (_db != null) return _db!;
    final base = await getDatabasesPath();
    _db = await openDatabase(
      p.join(base, 'netmonitor.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE surveys (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            location TEXT NOT NULL,
            timestamp TEXT NOT NULL,
            ssid TEXT NOT NULL,
            rssi INTEGER,
            ip TEXT NOT NULL,
            ping REAL,
            download REAL,
            upload REAL,
            note TEXT NOT NULL
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> insert(SurveyRecord record) async {
    if (kIsWeb) {
      _webStore.insert(
        0,
        SurveyRecord(
          id: _webSeq++,
          location: record.location,
          timestamp: record.timestamp,
          ssid: record.ssid,
          rssi: record.rssi,
          ip: record.ip,
          ping: record.ping,
          download: record.download,
          upload: record.upload,
          note: record.note,
        ),
      );
      return;
    }
    final database = await db;
    await database.insert('surveys', record.toMap());
  }

  Future<List<SurveyRecord>> all() async {
    if (kIsWeb) {
      return List<SurveyRecord>.unmodifiable(_webStore);
    }
    final database = await db;
    final rows = await database.query('surveys', orderBy: 'id DESC');
    return rows.map(SurveyRecord.fromMap).toList();
  }

  Future<void> delete(int id) async {
    if (kIsWeb) {
      _webStore.removeWhere((r) => r.id == id);
      return;
    }
    final database = await db;
    await database.delete('surveys', where: 'id = ?', whereArgs: [id]);
  }
}

void main() => runApp(const NetMonitorApp());

/// Bingkai layar ponsel saat aplikasi dibuka di browser.
/// Di HP Android, HomePage tetap tampil penuh.
class WebPhoneFrame extends StatelessWidget {
  final Widget child;

  const WebPhoneFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 720) return child;
        final phoneHeight = constraints.maxHeight > 920
            ? 844.0
            : (constraints.maxHeight - 36).clamp(560.0, 844.0);
        return ColoredBox(
          color: const Color(0xFFE7EEF5),
          child: Center(
            child: Container(
              width: 400,
              height: phoneHeight,
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(32),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class NetMonitorApp extends StatelessWidget {
  const NetMonitorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NetMonitor',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
      scaffoldBackgroundColor: const Color(0xFFF5F7FA),
    ),
    home: kIsWeb ? const WebPhoneFrame(child: HomePage()) : const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  String _location = campusLocations.first;
  Map<String, dynamic> _wifi = {'ssid': 'Belum dibaca', 'rssi': null, 'ip': '-'};
  double? _ping, _download, _upload;
  bool _busy = false;
  String _status = 'Hubungkan HP ke WiFi kampus, lalu mulai survei.';
  final _noteController = TextEditingController();
  List<SurveyRecord> _history = [];

  @override
  void initState() {
    super.initState();
    _refreshWifi();
    _loadHistory();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _refreshWifi() async {
    if (!kIsWeb) {
      final status = await Permission.locationWhenInUse.request();
      if (!status.isGranted && mounted) {
        setState(() => _status =
            'Izin lokasi ditolak. Android mungkin menyembunyikan nama SSID.');
      }
    }
    final info = await readWifi();
    if (mounted) { setState(() => _wifi = info);
    }
  }

  Future<void> _loadHistory() async {
    final rows = await SurveyDb.instance.all();
    if (mounted) setState(() => _history = rows);
  }

  Future<void> _runSurvey() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _ping = null;
      _download = null;
      _upload = null;
      _status = 'Mengukur latency...';
    });
    try {
      await _refreshWifi();
      final ping = await measureTcpLatency();
      if (mounted) { setState(() { _ping = ping; _status = 'Mengukur download...'; }); }
      final down = await measureDownloadMbps();
      if (mounted) { setState(() { _download = down; _status = 'Mengukur upload...'; }); }
      final up = await measureUploadMbps();
      if (mounted) { setState(() {
        _upload = up;
        _status = 'Selesai. Periksa hasil, lalu simpan ke riwayat.';
      }); }
    } finally {
      if (mounted) { setState(() => _busy = false); }
    }
  }

  Future<void> _saveSurvey() async {
    final record = SurveyRecord(
      location: _location,
      timestamp: DateTime.now().toIso8601String(),
      ssid: (_wifi['ssid'] ?? 'Tidak tersedia').toString(),
      rssi: _wifi['rssi'] is num ? (_wifi['rssi'] as num).toInt() : null,
      ip: (_wifi['ip'] ?? '-').toString(),
      ping: _ping,
      download: _download,
      upload: _upload,
      note: _noteController.text.trim(),
    );
    await SurveyDb.instance.insert(record);
    _noteController.clear();
    await _loadHistory();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hasil survei disimpan di HP.')),
      );
      setState(() => _tab = 1);
    }
  }

  Map<String, double> _locationScores() {
    final buckets = <String, List<double>>{};
    for (final record in _history) {
      final score = surveyScore(record);
      if (score != null) buckets.putIfAbsent(record.location, () => []).add(score);
    }
    return {
      for (final entry in buckets.entries)
        entry.key: entry.value.reduce((a, b) => a + b) / entry.value.length
    };
  }

  NetworkSnapshot _currentNetworkSnapshot() {
    return NetworkSnapshot(
      ssid: (_wifi['ssid'] ?? 'Belum dibaca').toString(),
      rssi: _wifi['rssi'] is num ? (_wifi['rssi'] as num).toInt() : null,
      ip: (_wifi['ip'] ?? '-').toString(),
      pingMs: _ping,
      downloadMbps: _download,
      uploadMbps: _upload,
    );
  }

  List<LocationSurveyStat> _buildLocationStats() {
    final grouped = <String, List<SurveyRecord>>{};
    for (final r in _history) {
      grouped.putIfAbsent(r.location, () => []).add(r);
    }
    final stats = <LocationSurveyStat>[];
    for (final entry in grouped.entries) {
      final records = entry.value;
      final scores = records.map(surveyScore).whereType<double>().toList();
      final pings = records.map((e) => e.ping).whereType<double>().toList();
      final downs = records.map((e) => e.download).whereType<double>().toList();
      final ups = records.map((e) => e.upload).whereType<double>().toList();
      final avgScore = scores.isEmpty
          ? 0.0
          : scores.reduce((a, b) => a + b) / scores.length;
      final notes = records
          .map((e) => e.note.trim())
          .where((n) => n.isNotEmpty)
          .toList();
      stats.add(
        LocationSurveyStat(
          location: entry.key,
          avgScore: avgScore,
          sampleCount: records.length,
          avgPing: pings.isEmpty
              ? null
              : pings.reduce((a, b) => a + b) / pings.length,
          avgDownload: downs.isEmpty
              ? null
              : downs.reduce((a, b) => a + b) / downs.length,
          avgUpload: ups.isEmpty
              ? null
              : ups.reduce((a, b) => a + b) / ups.length,
          latestNote: notes.isEmpty ? null : notes.first,
        ),
      );
    }
    return stats;
  }

  Future<NetworkSnapshot> _runChatbotQuickDiagnostic() async {
    await _refreshWifi();
    final ping = await measureTcpLatency();
    if (mounted) {
      setState(() => _ping = ping);
    }
    return _currentNetworkSnapshot();
  }

  void _navigateFromChatbot(int tabIndex, {String? selectedLocation}) {
    setState(() {
      _tab = tabIndex;
      if (selectedLocation != null &&
          campusLocations.contains(selectedLocation)) {
        _location = selectedLocation;
      }
    });
  }

  Future<void> _seedSampleData() async {
    // Data contoh hanya untuk mode debug, agar warna peta bisa dicek tanpa survei lapangan.
    for (var i = 0; i < campusLocations.length; i++) {
      final quality = i % 3; // 0 baik, 1 cukup, 2 buruk
      await SurveyDb.instance.insert(SurveyRecord(
        location: campusLocations[i],
        timestamp: DateTime.now().toIso8601String(),
        ssid: 'DATA CONTOH',
        rssi: [-50, -67, -82][quality],
        ip: '-',
        ping: [20.0, 50.0, 160.0][quality],
        download: [40.0, 20.0, 3.0][quality],
        upload: [15.0, 8.0, 1.0][quality],
        note: 'DATA CONTOH',
      ));
    }
    await _loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _surveyPage(),
      _historyPage(),
      _recommendationPage(),
      ChatbotScreen(
        isEmbedded: true,
        networkSnapshot: _currentNetworkSnapshot(),
        locationStats: _buildLocationStats(),
        campusLocations: campusLocations,
        onRunQuickDiagnostic: _runChatbotQuickDiagnostic,
        onRefreshWifi: _refreshWifi,
        onNavigateTab: _navigateFromChatbot,
      ),
      HeatmapView(records: _history, onSeedSampleData: _seedSampleData),
      ZoomModeView(onSaved: _loadHistory),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Icon(
            _tab == 3 ? Icons.auto_awesome_rounded : Icons.wifi_tethering_rounded,
            color: const Color(0xFF1769AA),
          ),
          const SizedBox(width: 10),
          Text(_tab == 3 ? 'Tanya Kami' : 'NetMonitor'),
        ]),
        actions: [
          if (_tab != 3) ...[
            IconButton(
              tooltip: 'Tanya Kami',
              onPressed: () => setState(() => _tab = 3),
              icon: const Icon(Icons.support_agent_outlined),
            ),
            IconButton(
              tooltip: 'Perbarui informasi WiFi',
              onPressed: _refreshWifi,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          if (value == 4) _loadHistory();
          setState(() => _tab = value);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.radar), label: 'Survei'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Rekomendasi'),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent_rounded),
            label: 'Tanya Kami',
          ),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Peta'),
          NavigationDestination(icon: Icon(Icons.video_call_outlined), label: 'Siap Zoom'),
        ],
      ),
    );
  }

  Widget _surveyPage() => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _introCard(),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('1. Pilih lokasi survei', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            key: ValueKey(_location),
            initialValue: _location,
            isExpanded: true,
            decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Lokasi kampus'),
            items: campusLocations.map((name) => DropdownMenuItem(value: name, child: Text(name))).toList(),
            onChanged: _busy ? null : (value) { if (value != null) setState(() => _location = value); },
          ),
          const SizedBox(height: 16),
          Text('2. Informasi jaringan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _infoRow(Icons.wifi, 'SSID', '${_wifi['ssid'] ?? '-'}'),
          _infoRow(Icons.network_wifi, 'Kekuatan sinyal (RSSI)', _wifi['rssi'] == null ? 'Tidak tersedia' : '${_wifi['rssi']} dBm'),
          _infoRow(Icons.router_outlined, 'IP lokal', '${_wifi['ip'] ?? '-'}'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _refreshWifi,
            icon: const Icon(Icons.refresh),
            label: const Text('Baca ulang informasi WiFi'),
          ),
        ]),
      )),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('3. Ukur kualitas koneksi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          _metricRow('Jeda koneksi', fmt(_ping, suffix: ' ms')),
          _metricRow('Download', fmt(_download, suffix: ' Mbps')),
          _metricRow('Upload', fmt(_upload, suffix: ' Mbps')),
          const SizedBox(height: 12),
          if (_busy) const LinearProgressIndicator(),
          Text(_status, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _busy ? null : _runSurvey,
            icon: const Icon(Icons.speed),
            label: Text(_busy ? 'Sedang mengukur...' : 'Mulai pengukuran'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
        ]),
      )),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('4. Catatan kondisi lokasi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Contoh: ramai, dekat stopkontak, cocok untuk rapat...',
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _busy ? null : _saveSurvey,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Simpan hasil survei'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          ),
          const SizedBox(height: 6),
          const Text('Simpan setelah pengukuran selesai. Nilai yang gagal akan disimpan sebagai data kosong, bukan nol.',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
      )),
    ],
  );

  Widget _introCard() => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF1769AA), Color(0xFF123C72)]),
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Temukan tempat nyaman untuk Zoom', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
      SizedBox(height: 6),
      Text('Ukur WiFi di 15 lokasi kampus. Ulangi pengukuran pada waktu berbeda untuk membandingkan kualitas koneksi.',
          style: TextStyle(color: Colors.white70)),
    ]),
  );

  Widget _infoRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 10),
      Expanded(child: Text(label)),
      const SizedBox(width: 8),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]),
  );

  Widget _metricRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Expanded(child: Text(label)),
      Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.bold))),
    ]),
  );

  Widget _historyPage() => FutureBuilder<List<SurveyRecord>>(
    future: SurveyDb.instance.all(),
    builder: (context, snapshot) {
      final rows = snapshot.data ?? _history;
      if (rows.isEmpty) {
        return const Center(child: Padding(
          padding: EdgeInsets.all(24),
          child: Text('Belum ada riwayat. Buka tab Survei untuk mengukur dan menyimpan hasil.'),
        ));
      }
      return ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: rows.length,
        itemBuilder: (context, index) {
          final r = rows[index];
          return Card(
            child: ListTile(
              isThreeLine: true,
              leading: const CircleAvatar(child: Icon(Icons.wifi)),
              title: Text(r.location),
              subtitle: Text(
                '${r.timestamp.replaceFirst('T', ' ').split('.').first}\n'
                'RSSI: ${r.rssi == null ? '-' : '${r.rssi} dBm'} · Ping: ${fmt(r.ping, suffix: ' ms')}\n'
                'Down: ${fmt(r.download, suffix: ' Mbps')} · Up: ${fmt(r.upload, suffix: ' Mbps')}',
              ),
              trailing: IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (r.id != null) await SurveyDb.instance.delete(r.id!);
                  await _loadHistory();
                },
              ),
            ),
          );
        },
      );
    },
  );

  Widget _recommendationPage() {
    final scores = _locationScores().entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Rekomendasi lokasi', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Urutan dari pengukuran yang lengkap. Ulangi di jam yang berbeda supaya peringkatnya lebih adil.'),
        const SizedBox(height: 12),
        Card(
          color: const Color(0xFFE8F1FA),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFB8D5ED)),
          ),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFF1769AA),
              child: Icon(Icons.support_agent_rounded, color: Colors.white, size: 20),
            ),
            title: const Text('Tanya Kami', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
            subtitle: const Text('Konsultasikan rekomendasi lokasi Zoom dan kualitas WiFi dengan asisten kami.', style: TextStyle(fontSize: 11.5)),
            trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
            onTap: () => setState(() => _tab = 3),
          ),
        ),
        const SizedBox(height: 12),
        if (scores.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(20),
            child: Text('Belum cukup data. Lakukan dan simpan pengukuran dengan ping, download, dan upload berhasil.'),
          ))
        else
          ...scores.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final item = entry.value;
            return Card(child: ListTile(
              leading: CircleAvatar(child: Text('$rank')),
              title: Text(item.key),
              subtitle: Text('Rata-rata skor: ${item.value.toStringAsFixed(1)}/100'),
              trailing: rank == 1 ? const Icon(Icons.emoji_events, color: Colors.amber) : null,
            ));
          }),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            await _loadHistory();
            if (mounted) setState(() {});
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Perbarui rekomendasi'),
        ),
      ],
    );
  }
}
