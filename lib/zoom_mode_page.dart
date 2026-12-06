import 'package:flutter/material.dart';
import 'main.dart';

enum MetricLevel {
  baik,
  cukup,
  buruk;

  String get label {
    switch (this) {
      case MetricLevel.baik:
        return 'Baik';
      case MetricLevel.cukup:
        return 'Cukup';
      case MetricLevel.buruk:
        return 'Buruk';
    }
  }

  Color get color {
    switch (this) {
      case MetricLevel.baik:
        return Colors.green;
      case MetricLevel.cukup:
        return Colors.amber;
      case MetricLevel.buruk:
        return Colors.red;
    }
  }
}

enum ZoomStatus {
  direkomendasikan,
  cukupStabil,
  kurangStabil;

  String get label {
    switch (this) {
      case ZoomStatus.direkomendasikan:
        return 'Direkomendasikan';
      case ZoomStatus.cukupStabil:
        return 'Cukup Stabil';
      case ZoomStatus.kurangStabil:
        return 'Kurang Stabil';
    }
  }

  Color get color {
    switch (this) {
      case ZoomStatus.direkomendasikan:
        return Colors.green;
      case ZoomStatus.cukupStabil:
        return Colors.amber;
      case ZoomStatus.kurangStabil:
        return Colors.red;
    }
  }
}

class ZoomThresholds {
  final int rssiBaik;
  final int rssiCukup;
  final double latencyBaik;
  final double latencyCukup;
  final double downloadBaik;
  final double downloadCukup;
  final double uploadBaik;
  final double uploadCukup;

  const ZoomThresholds({
    this.rssiBaik = -67,
    this.rssiCukup = -75,
    this.latencyBaik = 100.0,
    this.latencyCukup = 150.0,
    this.downloadBaik = 3.0,
    this.downloadCukup = 1.2,
    this.uploadBaik = 3.0,
    this.uploadCukup = 1.2,
  });
}

const zoomThresholds = ZoomThresholds();

MetricLevel? levelRssi(int? rssi, {ZoomThresholds thresholds = zoomThresholds}) {
  if (rssi == null) return null;
  if (rssi >= thresholds.rssiBaik) return MetricLevel.baik;
  if (rssi >= thresholds.rssiCukup) return MetricLevel.cukup;
  return MetricLevel.buruk;
}

MetricLevel? levelLatency(
  double? ping, {
  ZoomThresholds thresholds = zoomThresholds,
}) {
  if (ping == null) return null;
  if (ping <= thresholds.latencyBaik) return MetricLevel.baik;
  if (ping <= thresholds.latencyCukup) return MetricLevel.cukup;
  return MetricLevel.buruk;
}

MetricLevel? levelDownload(
  double? download, {
  ZoomThresholds thresholds = zoomThresholds,
}) {
  if (download == null) return null;
  if (download >= thresholds.downloadBaik) return MetricLevel.baik;
  if (download >= thresholds.downloadCukup) return MetricLevel.cukup;
  return MetricLevel.buruk;
}

MetricLevel? levelUpload(
  double? upload, {
  ZoomThresholds thresholds = zoomThresholds,
}) {
  if (upload == null) return null;
  if (upload >= thresholds.uploadBaik) return MetricLevel.baik;
  if (upload >= thresholds.uploadCukup) return MetricLevel.cukup;
  return MetricLevel.buruk;
}

class ZoomResult {
  final int? rssi;
  final double? ping;
  final double? download;
  final double? upload;
  final MetricLevel? rssiLevel;
  final MetricLevel? pingLevel;
  final MetricLevel? downloadLevel;
  final MetricLevel? uploadLevel;
  final double score;
  final ZoomStatus status;
  final List<String> advice;

  const ZoomResult({
    required this.rssi,
    required this.ping,
    required this.download,
    required this.upload,
    required this.rssiLevel,
    required this.pingLevel,
    required this.downloadLevel,
    required this.uploadLevel,
    required this.score,
    required this.status,
    required this.advice,
  });

  List<MetricLevel?> get levels => [
        rssiLevel,
        pingLevel,
        downloadLevel,
        uploadLevel,
      ];
}

double _metricPoints(MetricLevel? level) {
  switch (level) {
    case MetricLevel.baik:
      return 100.0;
    case MetricLevel.cukup:
      return 60.0;
    case MetricLevel.buruk:
    case null:
      return 0.0;
  }
}

ZoomResult evaluateZoom({
  int? rssi,
  double? ping,
  double? download,
  double? upload,
  ZoomThresholds thresholds = zoomThresholds,
}) {
  final rssiLvl = levelRssi(rssi, thresholds: thresholds);
  final pingLvl = levelLatency(ping, thresholds: thresholds);
  final downLvl = levelDownload(download, thresholds: thresholds);
  final upLvl = levelUpload(upload, thresholds: thresholds);
  final levels = [rssiLvl, pingLvl, downLvl, upLvl];

  final ZoomStatus status;
  if (levels.every((l) => l == MetricLevel.baik)) {
    status = ZoomStatus.direkomendasikan;
  } else if (levels.any((l) => l == null || l == MetricLevel.buruk)) {
    status = ZoomStatus.kurangStabil;
  } else {
    status = ZoomStatus.cukupStabil;
  }

  final score = (levels.map(_metricPoints).reduce((a, b) => a + b)) / 4.0;

  final advice = <String>[];
  if (rssiLvl == null) {
    advice.add('Sinyal WiFi (RSSI) gagal diukur. Ulangi pengujian.');
  } else if (rssiLvl != MetricLevel.baik) {
    advice.add('Sinyal lemah. Pindah lebih dekat ke access point.');
  }

  if (pingLvl == null) {
    advice.add('Latency gagal diukur. Ulangi pengujian.');
  } else if (pingLvl != MetricLevel.baik) {
    advice.add('Latency tinggi. Hindari jam ramai atau gunakan jaringan lain.');
  }

  if (downLvl == null) {
    advice.add('Download gagal diukur. Ulangi pengujian.');
  } else if (downLvl != MetricLevel.baik) {
    advice.add('Bandwidth download rendah. Matikan video atau tutup aplikasi lain.');
  }

  if (upLvl == null) {
    advice.add('Upload gagal diukur. Ulangi pengujian.');
  } else if (upLvl != MetricLevel.baik) {
    advice.add('Bandwidth upload rendah. Matikan video atau tutup aplikasi lain.');
  }

  return ZoomResult(
    rssi: rssi,
    ping: ping,
    download: download,
    upload: upload,
    rssiLevel: rssiLvl,
    pingLevel: pingLvl,
    downloadLevel: downLvl,
    uploadLevel: upLvl,
    score: score,
    status: status,
    advice: advice,
  );
}

class ZoomModeView extends StatefulWidget {
  final VoidCallback? onSaved;

  const ZoomModeView({super.key, this.onSaved});

  @override
  State<ZoomModeView> createState() => _ZoomModeViewState();
}

class _ZoomModeViewState extends State<ZoomModeView> {
  String _location = campusLocations.first;
  bool _busy = false;
  String _statusText = 'Tekan tombol untuk menguji kesiapan koneksi Zoom.';
  Map<String, dynamic> _wifi = const {
    'ssid': 'Tidak tersedia',
    'rssi': null,
    'ip': '-',
  };
  ZoomResult? _result;

  Future<void> _runZoomTest() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _statusText = 'Mengukur sinyal...';
    });
    try {
      final wifi = await readWifi();
      final rssi = wifi['rssi'] is num ? (wifi['rssi'] as num).toInt() : null;
      if (mounted) {
        setState(() {
          _wifi = wifi;
          _statusText = 'Mengukur latency...';
        });
      }

      final ping = await measureTcpLatency();
      if (mounted) {
        setState(() => _statusText = 'Mengukur download...');
      }

      final download = await measureDownloadMbps();
      if (mounted) {
        setState(() => _statusText = 'Mengukur upload...');
      }

      final upload = await measureUploadMbps();
      final result = evaluateZoom(
        rssi: rssi,
        ping: ping,
        download: download,
        upload: upload,
      );
      if (mounted) {
        setState(() {
          _result = result;
          _statusText = 'Pengujian selesai.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _saveResult() async {
    final result = _result;
    if (result == null) return;
    final record = SurveyRecord(
      location: _location,
      timestamp: DateTime.now().toIso8601String(),
      ssid: (_wifi['ssid'] ?? 'Tidak tersedia').toString(),
      rssi: result.rssi,
      ip: (_wifi['ip'] ?? '-').toString(),
      ping: result.ping,
      download: result.download,
      upload: result.upload,
      note: 'MODE SIAP ZOOM',
    );
    await SurveyDb.instance.insert(record);
    widget.onSaved?.call();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hasil disimpan')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Mode Siap Zoom',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Uji sinyal WiFi, latency, download, dan upload sekaligus untuk menilai kesiapan rapat video.',
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _location,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Lokasi kampus',
                  ),
                  items: campusLocations
                      .map((name) => DropdownMenuItem(
                            value: name,
                            child: Text(name),
                          ))
                      .toList(),
                  onChanged: _busy
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _location = value);
                          }
                        },
                ),
                const SizedBox(height: 12),
                if (_busy) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                ],
                Text(
                  _statusText,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _busy ? null : _runZoomTest,
                  icon: const Icon(Icons.video_call_outlined),
                  label: Text(_busy ? 'Sedang menguji...' : 'Uji Siap Zoom'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (result != null) ...[
          const SizedBox(height: 12),
          _statusCard(result),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detail metrik',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _metricTile(
                    label: 'Sinyal WiFi (RSSI)',
                    value: fmt(
                      result.rssi?.toDouble(),
                      suffix: ' dBm',
                      digits: 0,
                    ),
                    level: result.rssiLevel,
                    thresholdText:
                        'Baik ≥ ${zoomThresholds.rssiBaik} dBm · Cukup ${zoomThresholds.rssiBaik - 1}..${zoomThresholds.rssiCukup} dBm',
                  ),
                  const Divider(height: 16),
                  _metricTile(
                    label: 'Latency',
                    value: fmt(result.ping, suffix: ' ms'),
                    level: result.pingLevel,
                    thresholdText:
                        'Baik ≤ ${zoomThresholds.latencyBaik.toStringAsFixed(0)} ms · Cukup ≤ ${zoomThresholds.latencyCukup.toStringAsFixed(0)} ms',
                  ),
                  const Divider(height: 16),
                  _metricTile(
                    label: 'Download',
                    value: fmt(result.download, suffix: ' Mbps'),
                    level: result.downloadLevel,
                    thresholdText:
                        'Baik ≥ ${zoomThresholds.downloadBaik.toStringAsFixed(1)} Mbps · Cukup ≥ ${zoomThresholds.downloadCukup.toStringAsFixed(1)} Mbps',
                  ),
                  const Divider(height: 16),
                  _metricTile(
                    label: 'Upload',
                    value: fmt(result.upload, suffix: ' Mbps'),
                    level: result.uploadLevel,
                    thresholdText:
                        'Baik ≥ ${zoomThresholds.uploadBaik.toStringAsFixed(1)} Mbps · Cukup ≥ ${zoomThresholds.uploadCukup.toStringAsFixed(1)} Mbps',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saran',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (result.advice.isEmpty)
                    const Text(
                      'Semua metrik memenuhi syarat untuk panggilan Zoom.',
                    )
                  else
                    ...result.advice.map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _busy ? null : _saveResult,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Simpan ke riwayat'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Ambang batas mengacu pada kebutuhan bandwidth Zoom dan pedoman sinyal WiFi umum.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.black54,
              ),
        ),
      ],
    );
  }

  Widget _statusCard(ZoomResult result) {
    final bgColor = result.status.color;
    final fgColor = bgColor == Colors.amber ? Colors.black : Colors.white;
    return Card(
      color: bgColor,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result.status.label,
              style: TextStyle(
                color: fgColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Skor kualitas: ${result.score.toStringAsFixed(0)}/100',
              style: TextStyle(
                color: fgColor,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required MetricLevel? level,
    required String thresholdText,
  }) {
    final badgeColor = level?.color ?? Colors.red;
    final badgeText = level?.label ?? 'Gagal';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  color: badgeColor == Colors.amber
                      ? Colors.orange.shade900
                      : badgeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          thresholdText,
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ],
    );
  }
}
