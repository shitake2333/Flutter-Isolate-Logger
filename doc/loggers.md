# Loggers

`flutter_isolate_logger` provides several built-in loggers to suit different needs. All loggers run heavy operations in a background isolate to ensure your UI remains smooth.

## ConsoleLogger

Outputs logs to the system console (stdout). Useful for development and debugging.

```dart
final consoleLogger = ConsoleLogger();

consoleLogger.info('Button clicked', 'UI');
```

## FileLogger

Writes logs to a file on the device's storage. It supports automatic log rotation based on file size.

### Configuration

* `logFilePath`: The absolute path to the log file.
* `maxFileSizeInBytes`: The size limit before rotation occurs (default: 10MB).
* `maxBackupFiles`: The number of backup files to keep (default: 5).
* `encoding`: File encoding (default: utf8).

```dart
final fileLogger = FileLogger(
  logFilePath: '/data/user/0/com.example.app/files/app.log',
  maxFileSizeInBytes: 5 * 1024 * 1024, // 5 MB
  maxBackupFiles: 3,
);
```

### Rotation Behavior

When `app.log` reaches the size limit:

1. `app.log.2` is renamed to `app.log.3` (if it exists).
2. `app.log.1` is renamed to `app.log.2`.
3. `app.log` is renamed to `app.log.1`.
4. A new `app.log` is created.

## RemoteLogger

Sends logs to a remote HTTP server. It features batching and buffering to minimize network requests.

### Configuration

* `serverUrl`: The endpoint URL.
* `headers`: Optional HTTP headers (e.g., for authentication).
* `batchSize`: Number of logs to buffer before sending (default: 10).
* `flushInterval`: Maximum time to wait before sending buffered logs (default: 5 seconds).
* `requestBodyBuilder`: Custom function to format the JSON body.

```dart
final remoteLogger = RemoteLogger(
  serverUrl: 'https://api.myapp.com/logs',
  headers: {'Authorization': 'Bearer my-token'},
  batchSize: 20,
  flushInterval: Duration(seconds: 10),
);
```

### Custom Request Body

By default, logs are sent as a JSON array of strings. You can customize this structure:

```dart
String myBodyBuilder(List<String> logs) {
  return jsonEncode({
    'app_version': '1.0.0',
    'logs': logs,
  });
}

final remoteLogger = RemoteLogger(
  serverUrl: '...',
  requestBodyBuilder: myBodyBuilder,
);
```

## MultiLogger

Combines multiple loggers into one. When you log to a `MultiLogger`, it delegates the message to all its children.

```dart
final multiLogger = MultiLogger(
  loggers: [
    ConsoleLogger(),
    FileLogger(logFilePath: '...'),
  ],
);

// This appears in console AND is written to file
multiLogger.info('User logged in', 'Auth');
```
