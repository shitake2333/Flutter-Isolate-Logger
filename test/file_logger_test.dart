import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';
import 'package:path/path.dart' as path;

void main() {
  group('FileLogger', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('file_logger_test');
      FlutterIsolateLogger.initialize();
    });

    tearDown(() async {
      await FlutterIsolateLogger.dispose();
      if (await tempDir.exists()) {
        try {
          await tempDir.delete(recursive: true);
        } catch (e) {
          print('Error deleting temp dir: $e');
        }
      }
    });

    test('writes logs in order (immediate write)', () async {
      final logFile = path.join(tempDir.path, 'test_immediate.log');
      final logger = FileLogger(logFilePath: logFile, batchSize: 1);

      const count = 100;
      for (var i = 0; i < count; i++) {
        logger.info('Log message $i', 'TestScope');
      }

      // Give time for async writes
      await Future.delayed(const Duration(seconds: 2));

      final file = File(logFile);
      expect(await file.exists(), isTrue);
      final lines = await file.readAsLines();

      // Filter empty lines if any
      final logLines = lines.where((l) => l.isNotEmpty).toList();

      expect(logLines.length, count);

      for (var i = 0; i < count; i++) {
        expect(logLines[i], contains('Log message $i'));
      }

      logger.dispose();
    });

    test('writes logs in order (buffered write)', () async {
      final logFile = path.join(tempDir.path, 'test_buffered.log');
      final logger = FileLogger(
        logFilePath: logFile,
        batchSize: 10,
        flushInterval: const Duration(milliseconds: 500),
      );

      const count = 55; // 5 full batches + 5 remaining
      for (var i = 0; i < count; i++) {
        logger.info('Log message $i', 'TestScope');
      }

      // Wait for flush interval
      await Future.delayed(const Duration(seconds: 2));

      // Dispose should also flush any remaining
      logger.dispose();

      // Give a little time for dispose flush to complete if it's async
      await Future.delayed(const Duration(milliseconds: 500));

      final file = File(logFile);
      expect(await file.exists(), isTrue);
      final lines = await file.readAsLines();

      final logLines = lines.where((l) => l.isNotEmpty).toList();

      expect(logLines.length, count);

      for (var i = 0; i < count; i++) {
        expect(logLines[i], contains('Log message $i'));
      }
    });
  });
}
