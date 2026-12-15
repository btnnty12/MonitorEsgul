import 'dart:async';

/// Simulasi probe jaringan untuk mode Web Preview (browser membatasi raw TCP socket).
Future<double?> measureTcpLatency() async {
  await Future<void>.delayed(const Duration(milliseconds: 350));
  return 28.4;
}

Future<double?> measureDownloadMbps() async {
  await Future<void>.delayed(const Duration(milliseconds: 500));
  return 24.8;
}

Future<double?> measureUploadMbps() async {
  await Future<void>.delayed(const Duration(milliseconds: 450));
  return 11.6;
}
