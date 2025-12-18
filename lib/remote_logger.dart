import 'dart:async';
import 'dart:io' as io;
import 'base_logger.dart';
import 'logger_worker.dart';

/// Function type for building the request body from a list of log strings.
/// Must be a static or top-level function to be passed to the worker isolate.
typedef RemoteRequestBodyBuilder = String Function(List<String> logs);

class RemoteLoggerWorker implements LoggerWorker {
  /// The server URL to send log messages to.
  final String serverUrl;

  /// Custom headers to include in the request.
  final Map<String, String>? headers;

  /// The number of logs to buffer before sending.
  final int batchSize;

  /// The interval at which to flush logs if the batch size hasn't been reached.
  final Duration flushInterval;

  /// Custom builder for the request body.
  final RemoteRequestBodyBuilder? requestBodyBuilder;

  final io.HttpClient _client = io.HttpClient();
  final List<String> _buffer = [];
  Timer? _timer;

  RemoteLoggerWorker({
    required this.serverUrl,
    this.headers,
    this.batchSize = 10,
    this.flushInterval = const Duration(seconds: 5),
    this.requestBodyBuilder,
  }) {
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(flushInterval, (_) => _flush());
  }

  @override
  Future<void> log(String message) async {
    _buffer.add(message);
    if (_buffer.length >= batchSize) {
      await _flush();
    }
  }

  Future<void> _flush() async {
    if (_buffer.isEmpty) return;

    final logsToSend = List<String>.from(_buffer);
    _buffer.clear();
    // Reset timer to avoid double flushing if triggered by batch size
    _startTimer();

    await _sendToServer(logsToSend);
  }

  Future<void> _sendToServer(List<String> jsonLogs) async {
    try {
      final request = await _client.postUrl(Uri.parse(serverUrl));
      request.headers.contentType = io.ContentType.json;

      if (headers != null) {
        headers!.forEach((key, value) {
          request.headers.add(key, value);
        });
      }

      String body;
      if (requestBodyBuilder != null) {
        body = requestBodyBuilder!(jsonLogs);
      } else {
        // Send as a JSON array
        body = '[${jsonLogs.join(',')}]';
      }
      request.write(body);

      final response = await request.close();
      response.drain();
    } catch (e) {
      io.stderr.writeln('Failed to send logs to server: $e');
      // Optionally re-add logs to buffer or handle failure
    }
  }

  @override
  Future<void> dispose() async {
    _timer?.cancel();
    await _flush(); // Try to send remaining logs
    _client.close();
  }
}

/// A logger that sends log messages to a remote server.
class RemoteLogger extends BaseLogger {
  /// The server URL to send log messages to.
  final String serverUrl;

  /// Custom headers to include in the request.
  final Map<String, String>? headers;

  /// The number of logs to buffer before sending.
  final int batchSize;

  /// The interval at which to flush logs if the batch size hasn't been reached.
  final Duration flushInterval;

  /// Custom builder for the request body.
  /// Must be a static or top-level function.
  final RemoteRequestBodyBuilder? requestBodyBuilder;

  RemoteLogger({
    required this.serverUrl,
    this.headers,
    this.batchSize = 10,
    this.flushInterval = const Duration(seconds: 5),
    this.requestBodyBuilder,
    super.formatter,
    super.dateFormatter,
  }) : super(
         id: '${DateTime.now().microsecondsSinceEpoch}_${serverUrl.hashCode}',
       ) {
    LogDispatcher.createWorker(id, {
      'worker': (RemoteLoggerWorker).toString(),
      'serverUrl': serverUrl,
      'headers': headers,
      'batchSize': batchSize,
      'flushIntervalMs': flushInterval.inMilliseconds,
      'requestBodyBuilder': requestBodyBuilder,
    });
  }
}
