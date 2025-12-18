import 'dart:io' as io;

import 'package:flutter_isolate_logger/base_logger.dart';
import 'package:flutter_isolate_logger/logger_worker.dart';

/// A logger worker that writes log messages to the console.
class ConsoleLoggerWorker implements LoggerWorker {
  io.IOSink? _sink;

  ConsoleLoggerWorker() {
    _sink = io.stdout;
  }

  Future<void> _ensureSink() async {
    if (_sink != null) return;
    _sink = io.stdout;
  }

  Future<void> _closeSink() async {
    await _sink?.flush();
    _sink?.close();
    _sink = null;
  }

  @override
  Future<void> log(String message) async {
    await _ensureSink();
    _sink?.writeln(message);
  }

  @override
  Future<void> dispose() async {
    await _closeSink();
  }
}

/// A logger that writes log messages to the console.
class ConsoleLogger extends BaseLogger {
  /// Creates a new instance of [ConsoleLogger].
  ///
  /// [formatter] is the default formatter for log messages. If not provided, a default formatter is used.
  /// [dateFormatter] is the optional date formatter for log messages.
  ConsoleLogger({super.formatter, super.dateFormatter})
    : super(
        id: '${DateTime.now().microsecondsSinceEpoch}_${io.stdout.hashCode}',
      ) {
    LogDispatcher.createWorker(id, {
      'worker': (ConsoleLoggerWorker).toString(),
    });
  }
}
