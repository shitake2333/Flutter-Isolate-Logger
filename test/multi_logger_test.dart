import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';
import 'package:logging/logging.dart';

class MockLogger extends BaseLogger {
  final List<String> logs = [];

  MockLogger() : super(id: 'mock');

  @override
  void log(
    Level level,
    String message,
    String scope,
    dynamic exception,
    StackTrace? stackTrace,
    LoggerFormatter formatter,
  ) {
    logs.add(message);
  }
}

void main() {
  group('MultiLogger', () {
    test('delegates logs to all loggers', () {
      final logger1 = MockLogger();
      final logger2 = MockLogger();
      final multiLogger = MultiLogger(loggers: [logger1, logger2]);

      multiLogger.info('Test message', 'Scope');

      expect(logger1.logs, hasLength(1));
      expect(logger1.logs.first, 'Test message');
      expect(logger2.logs, hasLength(1));
      expect(logger2.logs.first, 'Test message');
    });

    test('addLogger adds a logger', () {
      final logger1 = MockLogger();
      final multiLogger = MultiLogger(loggers: []);
      multiLogger.addLogger(logger1);

      multiLogger.info('Test message', 'Scope');

      expect(logger1.logs, hasLength(1));
    });

    test('removeLogger removes a logger', () {
      final logger1 = MockLogger();
      final multiLogger = MultiLogger(loggers: [logger1]);
      multiLogger.removeLogger(logger1);

      multiLogger.info('Test message', 'Scope');

      expect(logger1.logs, isEmpty);
    });
  });
}
