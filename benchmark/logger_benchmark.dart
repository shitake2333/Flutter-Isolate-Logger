import 'dart:async';
import 'dart:io';

import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';

Future<void> main() async {
  print('Starting benchmarks...');

  // Initialize
  FlutterIsolateLogger.initialize();

  // Setup Logger
  // We use FileLogger as it involves the full pipeline (formatting -> serialization -> isolate)
  // We use a temp file
  final tempDir = Directory.systemTemp.createTempSync('logger_benchmark');
  final logFile = '${tempDir.path}/benchmark.log';

  final logger = FileLogger(
    logFilePath: logFile,
    maxFileSizeInBytes: 1024 * 1024 * 100, // 100MB
  );

  // Warmup
  print('Warming up...');
  for (var i = 0; i < 100; i++) {
    logger.info('Warmup message $i', 'Warmup');
  }
  await Future.delayed(
    const Duration(milliseconds: 500),
  ); // Allow isolate to spin up

  // Benchmark 1: Simple Info Log
  print('\nRunning Benchmark: Simple Info Log');
  final stopwatch1 = Stopwatch()..start();
  const iterations1 = 10000;
  for (var i = 0; i < iterations1; i++) {
    logger.info('Benchmark message $i', 'Benchmark');
  }
  stopwatch1.stop();
  print(
    'Total time for $iterations1 iterations: ${stopwatch1.elapsedMilliseconds} ms',
  );
  print(
    'Average time per log: ${stopwatch1.elapsedMicroseconds / iterations1} µs',
  );
  print(
    'Throughput: ${(iterations1 / stopwatch1.elapsedMilliseconds * 1000).toStringAsFixed(2)} logs/sec',
  );

  // Benchmark 2: Log with Exception and StackTrace
  print('\nRunning Benchmark: Log with Exception and StackTrace');
  final exception = Exception('Benchmark Exception');
  final stackTrace = StackTrace.current;

  final stopwatch2 = Stopwatch()..start();
  const iterations2 = 10000;
  for (var i = 0; i < iterations2; i++) {
    logger.severe('Benchmark error $i', 'Benchmark', exception, stackTrace);
  }
  stopwatch2.stop();
  print(
    'Total time for $iterations2 iterations: ${stopwatch2.elapsedMilliseconds} ms',
  );
  print(
    'Average time per log: ${stopwatch2.elapsedMicroseconds / iterations2} µs',
  );
  print(
    'Throughput: ${(iterations2 / stopwatch2.elapsedMilliseconds * 1000).toStringAsFixed(2)} logs/sec',
  );

  // Cleanup
  logger.dispose();
  FlutterIsolateLogger.dispose();

  // Give some time for file handles to close
  await Future.delayed(const Duration(milliseconds: 2000));

  try {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  } catch (e) {
    print('Failed to delete temp dir: $e');
  }

  print('\nBenchmarks completed.');
  exit(0);
}
