import 'dart:convert';

import 'package:flutter_isolate_logger/logger_worker.dart';
import 'package:flutter_isolate_logger/console_logger.dart';
import 'package:flutter_isolate_logger/file_logger.dart';
import 'package:flutter_isolate_logger/remote_logger.dart';

export 'base_logger.dart';
export 'default_logger_formatter.dart';
export 'string_buffer_helper.dart';
export 'logger_worker.dart';
export 'file_logger.dart';
export 'console_logger.dart';
export 'remote_logger.dart';
export 'multi_logger.dart';

/// Initializes and manages the Flutter Logger system.
class FlutterIsolateLogger {
  /// Registers the built-in logger workers.
  static void initialize() {
    LogDispatcher.registerWorker(
      (FileLoggerWorker).toString(),
      _createFileLoggerWorker,
    );

    LogDispatcher.registerWorker(
      (RemoteLoggerWorker).toString(),
      _createRemoteLoggerWorker,
    );

    LogDispatcher.registerWorker(
      (ConsoleLoggerWorker).toString(),
      _createConsoleLoggerWorker,
    );
  }

  static LoggerWorker _createFileLoggerWorker(Map<String, dynamic> config) {
    return FileLoggerWorker(
      logFilePath: config['logFilePath'],
      maxFileSizeInBytes: config['maxFileSizeInBytes'],
      maxBackupFiles: config['maxBackupFiles'],
      encoding: config['encoding'] != null
          ? Encoding.getByName(config['encoding']) ?? utf8
          : utf8,
      batchSize: config['batchSize'] ?? 1,
      flushInterval: Duration(milliseconds: config['flushIntervalMs'] ?? 2000),
    );
  }

  static LoggerWorker _createRemoteLoggerWorker(Map<String, dynamic> config) {
    return RemoteLoggerWorker(
      serverUrl: config['serverUrl'],
      headers: config['headers'] != null
          ? Map<String, String>.from(config['headers'])
          : null,
      batchSize: config['batchSize'] ?? 10,
      flushInterval: Duration(milliseconds: config['flushIntervalMs'] ?? 5000),
      requestBodyBuilder: config['requestBodyBuilder'],
    );
  }

  static LoggerWorker _createConsoleLoggerWorker(Map<String, dynamic> config) {
    return ConsoleLoggerWorker();
  }

  /// Disposes of the Flutter Logger system.
  static Future<void> dispose() async {
    await LogDispatcher.dispose();
  }
}
