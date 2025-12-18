import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';

void main() {
  test('ConsoleLogger runs without error', () async {
    FlutterIsolateLogger.initialize();
    final logger = ConsoleLogger();
    logger.info('Test console message', 'TestScope');

    // Just ensure no exception is thrown and give it time to process
    await Future.delayed(const Duration(milliseconds: 500));

    logger.dispose();
    FlutterIsolateLogger.dispose();
  });
}
