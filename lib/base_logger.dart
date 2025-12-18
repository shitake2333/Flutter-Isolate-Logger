import 'package:flutter_isolate_logger/default_logger_formatter.dart';
import 'package:logging/logging.dart';

import 'logger_worker.dart';

/// Context information for a log entry.
class LogContext {
  /// The severity level of the log.
  final Level level;

  /// The log message.
  final String message;

  /// The timestamp of the log entry.
  final DateTime timestamp;

  /// The scope of the log.
  final String scope;

  /// The associated error or exception, if any.
  final dynamic throwable;

  /// The associated stack trace, if any.
  final StackTrace? stackTrace;

  /// Creates a new LogContext.
  /// [level] is the severity level of the log.
  /// [message] is the log message.
  /// [timestamp] is the timestamp of the log entry.
  /// [scope] is the scope of the log.
  /// [throwable] is the associated error or exception, if any.
  /// [stackTrace] is the associated stack trace, if any.
  LogContext({
    required this.level,
    required this.message,
    required this.timestamp,
    required this.scope,
    this.throwable,
    this.stackTrace,
  });
}

/// A function that formats log messages.
/// [context] contains all relevant information about the log entry.
typedef LoggerFormatter =
    String Function(LogContext context, LoggerDateFormatter? dateFormatter);

/// A function that formats DateTime objects to strings.
/// [dateTime] is the DateTime object to format.
typedef LoggerDateFormatter = String Function(DateTime dateTime);

/// Base class for loggers.
class BaseLogger {
  /// Unique identifier for the logger.
  final String id;

  /// The formatter for log messages.
  LoggerFormatter formatter;

  /// The date formatter for log messages.
  LoggerDateFormatter? dateFormatter;

  BaseLogger({required this.id, LoggerFormatter? formatter, this.dateFormatter})
    : formatter = formatter ?? DefaultLoggerFormatter.defaultFormatter;

  /// Writes a log entry.
  /// [level] is the severity level of the log.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [throwable] is an optional error or exception associated with the log.
  /// [stackTrace] is an optional stack trace associated with the log.
  /// [formatter] is a function to format the log message.
  void log(
    Level level,
    String message,
    String scope,
    dynamic exception,
    StackTrace? stackTrace,
    LoggerFormatter formatter,
  ) {
    final formattedMessage = formatter(
      LogContext(
        level: level,
        message: message,
        timestamp: DateTime.now(),
        scope: scope,
        throwable: exception,
        stackTrace: stackTrace,
      ),
      dateFormatter,
    );
    LogDispatcher.log(id, formattedMessage);
  }

  /// Logs an informational message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  void info(String message, String scope) {
    log(Level.INFO, message, scope, null, null, formatter);
  }

  /// Logs a warning message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  void warning(String message, String scope) {
    log(Level.WARNING, message, scope, null, null, formatter);
  }

  /// Logs a severe error message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [exception] is the associated exception.
  /// [stackTrace] is the associated stack trace.
  void severe(
    String message,
    String scope,
    Exception? exception,
    StackTrace? stackTrace,
  ) {
    log(Level.SEVERE, message, scope, exception, stackTrace, formatter);
  }

  /// Logs a shout message.
  /// [message] is the log message.
  /// [scope] is the scope or context of the log.
  /// [error] is the associated error.
  /// [stackTrace] is the associated stack trace.
  void shout(
    String message,
    String scope,
    Error? error,
    StackTrace? stackTrace,
  ) {
    StackTrace? currentStackTrace = stackTrace;
    if (error != null && currentStackTrace == null) {
      currentStackTrace = error.stackTrace;
    }
    log(Level.SHOUT, message, scope, error, currentStackTrace, formatter);
  }

  /// Disposes the logger and releases any resources.
  void dispose() {
    LogDispatcher.disposeWorker(id);
  }
}
