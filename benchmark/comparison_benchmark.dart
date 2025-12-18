import 'dart:async';
import 'dart:io';

import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';
import 'package:logger/logger.dart' as l;

// Naive FileOutput for 'logger' package to simulate main-thread file logging
class SyncFileOutput extends l.LogOutput {
  final File file;
  SyncFileOutput(this.file);

  @override
  void output(l.OutputEvent event) {
    for (var line in event.lines) {
      file.writeAsStringSync("$line\n", mode: FileMode.append);
    }
  }
}

Future<void> main() async {
  print('Starting comparison benchmarks...');

  // Setup paths
  final tempDir = Directory.systemTemp.createTempSync('logger_comparison');
  final flutterLoggerFile = '${tempDir.path}/flutter_isolate_logger.log';
  final loggerFile = '${tempDir.path}/logger.log';

  // --- Setup flutter_isolate_logger ---
  FlutterIsolateLogger.initialize();
  final fLogger = FileLogger(
    logFilePath: flutterLoggerFile,
    maxFileSizeInBytes: 1024 * 1024 * 100,
  );

  // --- Setup logger ---
  final lLogger = l.Logger(
    filter: l.ProductionFilter(),
    printer: l.SimplePrinter(), // Simple printer to be comparable
    output: SyncFileOutput(File(loggerFile)),
  );

  // Warmup
  print('Warming up...');
  for (var i = 0; i < 100; i++) {
    fLogger.info('Warmup', 'Warmup');
    lLogger.i('Warmup');
  }
  await Future.delayed(const Duration(milliseconds: 500));

  const iterations = 5000;

  // --- Benchmark flutter_isolate_logger ---
  print('\nRunning flutter_isolate_logger (Isolate File I/O)...');
  final sw1 = Stopwatch()..start();
  for (var i = 0; i < iterations; i++) {
    fLogger.info('Benchmark message $i', 'Benchmark');
  }
  sw1.stop();
  print(
    'flutter_isolate_logger: ${sw1.elapsedMilliseconds} ms (${iterations} logs Main Thread Block Time)',
  );
  print(
    'flutter_isolate_logger avg: ${(sw1.elapsedMicroseconds / iterations).toStringAsFixed(2)} µs/log',
  );

  // --- Benchmark logger (Sync File I/O) ---
  print('\nRunning logger (Sync File I/O)...');
  final sw2 = Stopwatch()..start();
  for (var i = 0; i < iterations; i++) {
    lLogger.i('Benchmark message $i');
  }
  sw2.stop();
  print(
    'logger: ${sw2.elapsedMilliseconds} ms (${iterations} logs Main Thread Block Time)',
  );
  print(
    'logger avg: ${(sw2.elapsedMicroseconds / iterations).toStringAsFixed(2)} µs/log',
  );

  // --- Comparison ---
  print('\n--- Results ---');
  final ratio = sw2.elapsedMicroseconds / sw1.elapsedMicroseconds;
  print(
    'flutter_isolate_logger is ${ratio.toStringAsFixed(1)}x faster on the main thread.',
  );

  // Cleanup
  fLogger.dispose();
  FlutterIsolateLogger.dispose();
  lLogger.close();

  await Future.delayed(const Duration(milliseconds: 200));
  try {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  } catch (e) {
    print('Failed to delete temp dir: $e');
  }
  exit(0);
}
