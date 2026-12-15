import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netmonitor/zoom_mode_page.dart';

void main() {
  group('Metric threshold boundaries', () {
    test('RSSI boundaries (-67, -68, -75, -76, null)', () {
      expect(levelRssi(-67), MetricLevel.baik);
      expect(levelRssi(-68), MetricLevel.cukup);
      expect(levelRssi(-75), MetricLevel.cukup);
      expect(levelRssi(-76), MetricLevel.buruk);
      expect(levelRssi(null), isNull);
    });

    test('Latency boundaries (100, 101, 150, 151, null)', () {
      expect(levelLatency(100), MetricLevel.baik);
      expect(levelLatency(101), MetricLevel.cukup);
      expect(levelLatency(150), MetricLevel.cukup);
      expect(levelLatency(151), MetricLevel.buruk);
      expect(levelLatency(null), isNull);
    });

    test('Download boundaries (3.0, 2.9, 1.2, 1.19, null)', () {
      expect(levelDownload(3.0), MetricLevel.baik);
      expect(levelDownload(2.9), MetricLevel.cukup);
      expect(levelDownload(1.2), MetricLevel.cukup);
      expect(levelDownload(1.19), MetricLevel.buruk);
      expect(levelDownload(null), isNull);
    });

    test('Upload boundaries (3.0, 2.9, 1.2, 1.19, null)', () {
      expect(levelUpload(3.0), MetricLevel.baik);
      expect(levelUpload(2.9), MetricLevel.cukup);
      expect(levelUpload(1.2), MetricLevel.cukup);
      expect(levelUpload(1.19), MetricLevel.buruk);
      expect(levelUpload(null), isNull);
    });
  });

  group('evaluateZoom verdicts and scores', () {
    test('all Baik yields direkomendasikan with score 100 and no advice', () {
      final res = evaluateZoom(
        rssi: -60,
        ping: 50,
        download: 10.0,
        upload: 5.0,
      );
      expect(res.status, ZoomStatus.direkomendasikan);
      expect(res.status.label, 'Direkomendasikan');
      expect(res.score, 100.0);
      expect(res.advice, isEmpty);
    });

    test('one Cukup yields cukupStabil with score 90', () {
      final res = evaluateZoom(
        rssi: -70, // cukup
        ping: 50,
        download: 10.0,
        upload: 5.0,
      );
      expect(res.status, ZoomStatus.cukupStabil);
      expect(res.status.label, 'Cukup Stabil');
      expect(res.score, 90.0);
      expect(res.advice.length, 1);
    });

    test('one Buruk yields kurangStabil with score 75', () {
      final res = evaluateZoom(
        rssi: -80, // buruk
        ping: 50,
        download: 10.0,
        upload: 5.0,
      );
      expect(res.status, ZoomStatus.kurangStabil);
      expect(res.status.label, 'Kurang Stabil');
      expect(res.score, 75.0);
      expect(res.advice.length, 1);
    });

    test('one null metric yields kurangStabil and advice mentions gagal', () {
      final res = evaluateZoom(
        rssi: -60,
        ping: null,
        download: 10.0,
        upload: 5.0,
      );
      expect(res.status, ZoomStatus.kurangStabil);
      expect(res.score, 75.0);
      expect(
        res.advice.any((a) => a.toLowerCase().contains('gagal')),
        isTrue,
      );
    });

    test('custom ZoomThresholds changes verdicts without changing logic', () {
      const stricter = ZoomThresholds(
        rssiBaik: -50,
        rssiCukup: -60,
        latencyBaik: 30,
        latencyCukup: 60,
        downloadBaik: 20.0,
        downloadCukup: 10.0,
        uploadBaik: 10.0,
        uploadCukup: 5.0,
      );
      final defaultRes = evaluateZoom(
        rssi: -65,
        ping: 50,
        download: 5.0,
        upload: 4.0,
      );
      final strictRes = evaluateZoom(
        rssi: -65,
        ping: 50,
        download: 5.0,
        upload: 4.0,
        thresholds: stricter,
      );
      expect(defaultRes.status, ZoomStatus.direkomendasikan);
      expect(strictRes.status, ZoomStatus.kurangStabil);
    });
  });

  group('ZoomModeView widget tests', () {
    testWidgets('pumps ZoomModeView and finds Uji Siap Zoom button', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ZoomModeView(),
          ),
        ),
      );

      expect(find.text('Uji Siap Zoom'), findsOneWidget);
      expect(find.text('Mode Siap Zoom'), findsOneWidget);
      expect(
        find.text(
          'Ambang batas mengacu pada kebutuhan bandwidth Zoom dan pedoman sinyal WiFi umum.',
        ),
        findsOneWidget,
      );
    });
  });
}
