# Getting Started

## Installation

Add `flutter_isolate_logger` to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_isolate_logger:
    path: /path/to/flutter_isolate_logger
```

Run `flutter pub get` to install the package.

## Initialization

Before using any logger, you must initialize the Flutter Logger system. This sets up the background isolate and registers the default worker types.

```dart
import 'package:flutter_isolate_logger/flutter_isolate_logger.dart';

void main() {
  // Initialize the logger system
  FlutterIsolateLogger.initialize();

  runApp(MyApp());
}
```

## Basic Usage

The simplest way to start logging is using the `ConsoleLogger`.

```dart
final logger = ConsoleLogger();

logger.info('Application started', 'Main');
logger.warning('Something looks fishy', 'Auth');
logger.severe('Something went wrong', 'Database', exception, stackTrace);
```

## Disposal

When your application exits or you no longer need logging (e.g., during testing teardown), dispose of the logger system to release resources and stop the background isolate.

```dart
FlutterIsolateLogger.dispose();
```
