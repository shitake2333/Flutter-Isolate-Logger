import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/base_logger.dart';
import 'package:logging/logging.dart';

class MockBaseLogger extends BaseLogger {
  final List<String> logs = [];

  MockBaseLogger({super.formatter}) : super(id: 'mock');

  @override
  void log(
    Level level,
    String message,
    String scope,
    dynamic exception,
    StackTrace? stackTrace,
    LoggerFormatter formatter,
  ) {
    logs.add('${level.name}: $message');
  }
}

void main() {
  group('BaseLogger', () {
    test('info logs with INFO level', () {
      final logger = MockBaseLogger();
      logger.info('Info message', 'Scope');
      expect(logger.logs.first, 'INFO: Info message');
    });

    test('warning logs with WARNING level', () {
      final logger = MockBaseLogger();
      logger.warning('Warning message', 'Scope');
      expect(logger.logs.first, 'WARNING: Warning message');
    });

    test('severe logs with SEVERE level', () {
      final logger = MockBaseLogger();
      logger.severe('Severe message', 'Scope', null, null);
      expect(logger.logs.first, 'SEVERE: Severe message');
    });

    test('shout logs with SHOUT level', () {
      final logger = MockBaseLogger();
      logger.shout('Shout message', 'Scope', null, null);
      expect(logger.logs.first, 'SHOUT: Shout message');
    });
  });
}
