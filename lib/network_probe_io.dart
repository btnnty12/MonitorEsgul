import 'dart:io';

Future<double?> measureTcpLatency() async {
  final watch = Stopwatch()..start();
  try {
    final socket = await Socket.connect('1.1.1.1', 443,
        timeout: const Duration(seconds: 4));
    watch.stop();
    socket.destroy();
    return watch.elapsedMicroseconds / 1000.0;
  } catch (_) {
    return null;
  }
}

Future<double?> measureDownloadMbps() async {
  HttpClient? client;
  try {
    client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final uri = Uri.parse('https://speed.cloudflare.com/__down?bytes=3000000');
    final watch = Stopwatch()..start();
    final request = await client.getUrl(uri).timeout(const Duration(seconds: 10));
    final response = await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) return null;
    var bytes = 0;
    await for (final chunk in response.timeout(const Duration(seconds: 15))) {
      bytes += chunk.length;
    }
    watch.stop();
    if (bytes == 0 || watch.elapsedMicroseconds == 0) {
      return null;
    }
    return bytes * 8 / (watch.elapsedMicroseconds / 1000000) / 1000000;
  } catch (_) {
    return null;
  } finally {
    client?.close(force: true);
  }
}

Future<double?> measureUploadMbps() async {
  HttpClient? client;
  try {
    client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final payload = List<int>.generate(500000, (i) => (i * 31 + 17) % 256);
    final uri = Uri.parse('https://speed.cloudflare.com/__up');
    final watch = Stopwatch()..start();
    final request = await client.postUrl(uri).timeout(const Duration(seconds: 10));
    request.headers.contentType = ContentType.binary;
    request.contentLength = payload.length;
    request.add(payload);
    final response = await request.close().timeout(const Duration(seconds: 20));
    await response.drain<void>();
    watch.stop();
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        watch.elapsedMicroseconds == 0) {
      return null;
    }
    return payload.length * 8 / (watch.elapsedMicroseconds / 1000000) / 1000000;
  } catch (_) {
    return null;
  } finally {
    client?.close(force: true);
  }
}
