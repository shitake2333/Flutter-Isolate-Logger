import 'dart:convert';

import 'package:flutter_isolate_logger/string_buffer_helper.dart';
import 'package:logging/logging.dart';
import 'base_logger.dart';
import 'package:stack_trace/stack_trace.dart';

/// A collection of default formatters for log messages.
class DefaultLoggerFormatter {
  /// Default date formatter that converts DateTime to ISO 8601 string with space separator.
  static LoggerDateFormatter defaultDateFormatter = (DateTime dateTime) =>
      dateTime.toIso8601String().replaceAll('T', ' ');

  /// Default date formatter for JSON logs that converts DateTime to UTC ISO 8601 string.
  static LoggerDateFormatter defaultJsonDateFormatter = (DateTime dateTime) =>
      dateTime.toUtc().toIso8601String();

  /// Default log message formatter.
  /// Formats the log message with timestamp, level, scope, message, and exception if present.
  ///
  /// example:
  /// ```log
  /// [2024-06-01T12:00:00.000Z] [SHOUT] [App] This is a log message
  ///   Exception: SomeException
  ///```
  static LoggerFormatter defaultFormatter =
      (LogContext context, LoggerDateFormatter? dateFormatter) {
        final buffer = IndentingStringBuffer();
        final now = context.timestamp;
        final timeString = dateFormatter != null
            ? dateFormatter(now)
            : defaultDateFormatter(now);
        buffer.writeRaw(timeString);
        buffer.writeRaw(' [${context.level.name}]');
        buffer.writeRaw(' [${context.scope}]');
        buffer.writeRaw(' ${context.message}');

        if (context.throwable != null || context.stackTrace != null) {
          buffer.newLine();
          buffer.indent();
          if (context.throwable != null) {
            if (context.throwable is Exception) {
              buffer.writeBlock(
                '\x1B[31mException: ${context.throwable}\x1B[0m',
              );
            } else {
              buffer.writeBlock('\x1B[31mError: ${context.throwable}\x1B[0m');
            }
          }
          if (context.stackTrace != null) {
            buffer.writeLine('StackTrace:');
            buffer.writeBlock(Trace.from(context.stackTrace!).terse.toString());
          }
          buffer.outdent();
        }
        return buffer.toString();
      };

  /// Console log message formatter with ANSI color codes.
  /// Formats the log message with colored timestamp, level, scope, message, and exception if present. And uses ansicolors to differentiate log levels.
  static LoggerFormatter consoleFormatter =
      (LogContext context, LoggerDateFormatter? dateFormatter) {
        final buffer = IndentingStringBuffer();

        // Timestamp: Grey
        buffer.writeRaw('\x1B[90m');
        final now = context.timestamp;
        final timeString = dateFormatter != null
            ? dateFormatter(now)
            : defaultDateFormatter(now);
        buffer.writeRaw(timeString);
        buffer.writeRaw('\x1B[0m');

        buffer.writeRaw(' ');

        // Level: Colored
        String levelColor = '';
        switch (context.level) {
          case Level.FINER:
          case Level.FINE:
          case Level.CONFIG:
          case Level.INFO:
            levelColor = '\x1B[32m'; // Green
            break;
          case Level.WARNING:
            levelColor = '\x1B[33m'; // Yellow
            break;
          case Level.SHOUT:
          case Level.SEVERE:
            levelColor = '\x1B[31m'; // Red
            break;
          default:
            levelColor = '\x1B[34m'; // Blue
        }

        buffer.writeRaw(levelColor);
        buffer.writeRaw('[${context.level.name.toLowerCase()}]');
        buffer.writeRaw('\x1B[0m');

        if (context.scope.isNotEmpty) {
          buffer.writeRaw(' [${context.scope}]');
        }

        buffer.writeRaw(' ${context.message}');

        if (context.throwable != null || context.stackTrace != null) {
          buffer.newLine();
          buffer.indent();
          if (context.throwable != null) {
            if (context.throwable is Exception) {
              buffer.writeBlock(
                '\x1B[31mException: ${context.throwable}\x1B[0m',
              );
            } else {
              buffer.writeBlock('\x1B[31mError: ${context.throwable}\x1B[0m');
            }
          }
          if (context.stackTrace != null) {
            buffer.writeLine('StackTrace:');
            buffer.writeBlock(Trace.from(context.stackTrace!).terse.toString());
          }
          buffer.outdent();
        }
        return buffer.toString();
      };

  /// JSON log message formatter.
  /// Formats the log message as a JSON object with timestamp, level, scope, message, and exception if present.
  static LoggerFormatter jsonLoggerFormatter =
      (LogContext context, LoggerDateFormatter? dateFormatter) {
        final logMap = {
          'timestamp': dateFormatter != null
              ? dateFormatter(context.timestamp)
              : defaultJsonDateFormatter(context.timestamp),
          'level': context.level.name,
          'scope': context.scope,
          'message': context.message,
          'throwable': context.throwable?.toString(),
          'stackTrace': context.stackTrace != null
              ? Trace.from(context.stackTrace!).terse.toString()
              : null,
        };
        return jsonEncode(logMap);
      };
}
