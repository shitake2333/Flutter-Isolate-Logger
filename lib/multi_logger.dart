import 'package:logging/logging.dart';
import 'base_logger.dart';

/// A logger that delegates log entries to multiple underlying loggers.
class MultiLogger extends BaseLogger {
  /// The list of underlying loggers.
  final List<BaseLogger> loggers;

  MultiLogger({required this.loggers, super.formatter, super.dateFormatter})
    : super(id: '${DateTime.now().microsecondsSinceEpoch}_${loggers.hashCode}');

  /// Adds a logger to the list of underlying loggers.
  void addLogger(BaseLogger logger) {
    loggers.add(logger);
  }

  /// Removes a logger from the list of underlying loggers.
  void removeLogger(BaseLogger logger) {
    loggers.remove(logger);
  }

  /// Writes a log entry.
  /// [level] is the severity level of the log.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [throwable] is an optional error or exception associated with the log.
  /// [stackTrace] is an optional stack trace associated with the log.
  /// [formatter] is a function to format the log message.
  @override
  void log(
    Level level,
    String message,
    String scope,
    dynamic exception,
    StackTrace? stackTrace,
    LoggerFormatter formatter,
  ) {
    for (final logger in loggers) {
      logger.log(level, message, scope, exception, stackTrace, formatter);
    }
  }

  /// Logs an informational message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  @override
  void info(String message, String scope) {
    for (final logger in loggers) {
      logger.info(message, scope);
    }
  }

  /// Logs a warning message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  @override
  void warning(String message, String scope) {
    for (final logger in loggers) {
      logger.warning(message, scope);
    }
  }

  /// Logs a severe error message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [exception] is the associated exception.
  /// [stackTrace] is the associated stack trace.
  @override
  void severe(
    String message,
    String scope,
    Exception? exception,
    StackTrace? stackTrace,
  ) {
    for (final logger in loggers) {
      logger.severe(message, scope, exception, stackTrace);
    }
  }

  /// Logs a shout message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [error] is the associated error.
  /// [stackTrace] is the associated stack trace.
  @override
  void shout(
    String message,
    String scope,
    Error? error,
    StackTrace? stackTrace,
  ) {
    for (final logger in loggers) {
      logger.shout(message, scope, error, stackTrace);
    }
  }

  /// Disposes the logger and releases any resources.
  @override
  void dispose() {
    for (final logger in loggers) {
      logger.dispose();
    }
  }
}
