import 'dart:async';
import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:flutter_isolate_logger/base_logger.dart';
import 'package:flutter_isolate_logger/logger_worker.dart';

/// A logger worker that writes log messages to a file with rotation.
class FileLoggerWorker implements LoggerWorker {
  /// The path to the log file.
  final String logFilePath;

  /// The maximum size of the log file in bytes before rotation.
  final int maxFileSizeInBytes;

  /// The maximum number of backup files to keep.
  final int maxBackupFiles;

  /// The encoding to use for writing to the file.
  final Encoding encoding;

  /// The number of log messages to buffer before writing to the file.
  final int batchSize;

  /// The interval at which to flush the buffer to the file.
  final Duration flushInterval;

  io.IOSink? _sink;
  final List<String> _buffer = [];
  Timer? _timer;

  FileLoggerWorker({
    required this.logFilePath,
    required this.maxFileSizeInBytes,
    required this.maxBackupFiles,
    Encoding? encoding,
    this.batchSize = 1,
    this.flushInterval = const Duration(seconds: 2),
  }) : encoding = encoding ?? utf8 {
    if (batchSize > 1) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    if (batchSize > 1) {
      _timer = Timer.periodic(flushInterval, (_) => _flush());
    }
  }

  Future<void> _ensureSink() async {
    if (_sink != null) return;

    final file = io.File(logFilePath);
    if (!await file.exists()) {
      await file.create(recursive: true);
    }
    _sink = file.openWrite(mode: io.FileMode.append, encoding: encoding);
  }

  Future<void> _rotateLog() async {
    final file = io.File(logFilePath);
    if (await file.exists() && await file.length() > maxFileSizeInBytes) {
      await _sink?.close();
      _sink = null;

      for (int i = maxBackupFiles - 1; i >= 1; i--) {
        final backupFile = io.File('$logFilePath.$i');
        if (await backupFile.exists()) {
          await backupFile.rename('$logFilePath.${i + 1}');
        }
      }

      await file.rename('$logFilePath.1');
      await _ensureSink();
    }
  }

  Future<void> _flush() async {
    if (_buffer.isEmpty) return;
    final logs = List<String>.from(_buffer);
    _buffer.clear();

    await _ensureSink();
    await _rotateLog();

    for (var msg in logs) {
      _sink?.writeln(msg);
    }
  }

  @override
  Future<void> log(String message) async {
    if (batchSize <= 1) {
      await _ensureSink();
      await _rotateLog();
      _sink?.writeln(message);
    } else {
      _buffer.add(message);
      if (_buffer.length >= batchSize) {
        await _flush();
      }
    }
  }

  @override
  Future<void> dispose() async {
    _timer?.cancel();
    if (_buffer.isNotEmpty) {
      try {
        await _ensureSink();
        await _rotateLog();
        for (var msg in _buffer) {
          _sink?.writeln(msg);
        }
        _buffer.clear();
      } catch (e) {
        // Ignore errors during dispose
        if (kDebugMode) {
          print('Error flushing logs on dispose: $e');
        }
      }
    }
    await _sink?.close();
  }
}

/// A logger that writes logs to a file asynchronously using an isolate.
///
/// This logger supports file rotation based on size.
class FileLogger extends BaseLogger {
  /// The path to the log file.
  final String logFilePath;

  /// The maximum size of the log file in bytes before rotation.
  final int maxFileSizeInBytes;

  /// The maximum number of backup files to keep.
  final int maxBackupFiles;

  /// The encoding to use for writing to the file.
  Encoding encoding;

  /// The number of log messages to buffer before writing to the file.
  final int batchSize;

  /// The interval at which to flush the buffer to the file.
  final Duration flushInterval;

  /// Creates a new instance of [FileLogger].
  ///
  /// [logFilePath] is the path to the log file.
  /// [maxFileSizeInBytes] is the maximum size of the log file in bytes before rotation. Defaults to 10MB.
  /// [maxBackupFiles] is the maximum number of backup files to keep. Defaults to 5.
  /// [encoding] is the encoding to use for writing to the file. Defaults to [utf8].
  /// [batchSize] is the number of log messages to buffer before writing to the file. Defaults to 1 (no buffering).
  /// [flushInterval] is the interval at which to flush the buffer to the file. Defaults to 2 seconds.
  /// [formatter] is the default formatter for log messages. If not provided, a default formatter is used.
  FileLogger({
    required this.logFilePath,
    this.maxFileSizeInBytes = 10 * 1024 * 1024,
    this.maxBackupFiles = 5,
    this.encoding = utf8,
    this.batchSize = 1,
    this.flushInterval = const Duration(seconds: 2),
    super.formatter,
    super.dateFormatter,
  }) : super(
         id: '${DateTime.now().microsecondsSinceEpoch}_${logFilePath.hashCode}',
       ) {
    LogDispatcher.createWorker(id, {
      'worker': (FileLoggerWorker).toString(),
      'logFilePath': logFilePath,
      'maxFileSizeInBytes': maxFileSizeInBytes,
      'maxBackupFiles': maxBackupFiles,
      'encoding': encoding.name,
      'batchSize': batchSize,
      'flushIntervalMs': flushInterval.inMilliseconds,
    });
  }
}
