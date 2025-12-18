import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/default_logger_formatter.dart';
import 'package:flutter_isolate_logger/base_logger.dart';
import 'package:logging/logging.dart';

void main() {
  group('DefaultLoggerFormatter', () {
    test('defaultFormatter formats correctly without exception', () {
      final context = LogContext(
        level: Level.INFO,
        message: 'Test message',
        timestamp: DateTime(2023, 1, 1, 12, 0, 0),
        scope: 'TestScope',
      );

      final result = DefaultLoggerFormatter.defaultFormatter(context, null);
      expect(result, contains('2023-01-01 12:00:00.000'));
      expect(result, contains('[INFO]'));
      expect(result, contains('[TestScope]'));
      expect(result, contains('Test message'));
    });

    test('defaultFormatter formats correctly with exception', () {
      final context = LogContext(
        level: Level.SEVERE,
        message: 'Error occurred',
        timestamp: DateTime(2023, 1, 1, 12, 0, 0),
        scope: 'TestScope',
        throwable: Exception('Test Exception'),
      );

      final result = DefaultLoggerFormatter.defaultFormatter(context, null);
      expect(result, contains('Error occurred'));
      expect(result, contains('Exception: Test Exception'));
    });

    test('jsonLoggerFormatter formats as JSON', () {
      final context = LogContext(
        level: Level.INFO,
        message: 'Test message',
        timestamp: DateTime(2023, 1, 1, 12, 0, 0),
        scope: 'TestScope',
      );

      final result = DefaultLoggerFormatter.jsonLoggerFormatter(context, null);
      expect(result, contains('"level":"INFO"'));
      expect(result, contains('"message":"Test message"'));
      expect(result, contains('"scope":"TestScope"'));
    });
  });
}
