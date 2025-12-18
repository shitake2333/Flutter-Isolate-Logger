# Customization

## Log Formatting

You can customize how log messages are formatted by providing a `LoggerFormatter` function to any logger.

The formatter receives a `LogContext` containing details about the log (level, message, timestamp, etc.) and an optional `LoggerDateFormatter`.

### Default Format

The default format is:
`YYYY-MM-DD HH:MM:SS.mmm [Level] [Scope] Message`

### Custom Formatter Example

```dart
String myCustomFormatter(LogContext context, LoggerDateFormatter? dateFormatter) {
  final time = dateFormatter?.call(context.timestamp) ?? context.timestamp.toString();
  return '$time ${context.level.name} - ${context.message}';
}

final logger = ConsoleLogger(
  formatter: myCustomFormatter,
);
```

## Date Formatting

You can also customize just the date portion of the log.

```dart
String myDateFormatter(DateTime date) {
  return '${date.hour}:${date.minute}';
}

final logger = ConsoleLogger(
  dateFormatter: myDateFormatter,
);
```

## Log Levels

`flutter_isolate_logger` uses the standard levels from the `logging` package:

* `Level.ALL`
* `Level.FINEST`
* `Level.FINER`
* `Level.FINE`
* `Level.CONFIG`
* `Level.INFO`
* `Level.WARNING`
* `Level.SEVERE`
* `Level.SHOUT`
* `Level.OFF`

You can filter logs by setting the `level` property on the logger (if supported by the specific implementation, currently filtering is typically done at the call site or by wrapping loggers).
