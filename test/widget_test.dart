import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netmonitor/chatbot_screen.dart';

void main() {
  testWidgets(
      'ChatbotScreen displays modern interactive welcome UI and input bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.textContaining('Bantu cek WiFi untuk Zoom'),
      findsWidgets,
    );
    expect(find.text('Belum terhubung'), findsOneWidget);
    expect(find.text('Pilih lokasi'), findsOneWidget);
    expect(find.text('Semua pertanyaan'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('User can type a location query and see real survey insight',
      (WidgetTester tester) async {
    const sampleStats = [
      LocationSurveyStat(
        location: 'Perpustakaan',
        avgScore: 91.5,
        sampleCount: 3,
        avgPing: 24.0,
        avgDownload: 32.5,
        avgUpload: 14.2,
        latestNote: 'Tenang, sinyal kencang',
      ),
    ];

    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotScreen(
          locationStats: sampleStats,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.byType(TextField), 'Gimana wifi di perpus?');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(find.text('Gimana wifi di perpus?'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Perpustakaan'), findsOneWidget);
    expect(find.textContaining('91.5/100'), findsOneWidget);
    expect(find.textContaining('Tenang, sinyal kencang'), findsOneWidget);
  });

  testWidgets(
      'Live diagnostic quick check runs callback and shows readiness card',
      (WidgetTester tester) async {
    var diagnosticCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ChatbotScreen(
          onRunQuickDiagnostic: () async {
            diagnosticCalled = true;
            return const NetworkSnapshot(
              ssid: 'EsaUnggul-Student',
              rssi: -54,
              ip: '10.10.2.15',
              pingMs: 28,
              downloadMbps: 24.5,
              uploadMbps: 11.2,
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Cek WiFi sekarang'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(diagnosticCalled, isTrue);
    expect(find.text('EsaUnggul-Student'), findsOneWidget);
    expect(find.text('-54 dBm'), findsOneWidget);
    expect(find.text('28 ms'), findsOneWidget);
    expect(find.text('Siap Zoom HD & Kamera'), findsOneWidget);
  });

  testWidgets('Location picker opens and queries selected campus spot',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Pilih lokasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Pilih lokasi kampus'), findsOneWidget);

    await tester.tap(find.text('Kantin'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Cek kondisi WiFi di Kantin'), findsOneWidget);
    expect(find.text('Kantin'), findsWidgets);
  });

  testWidgets('FAQ catalog opens inside a bounded dialog',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChatbotScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Semua pertanyaan'));
    await tester.pump();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Cari panduan berdasarkan topik'), findsOneWidget);
  });
}
