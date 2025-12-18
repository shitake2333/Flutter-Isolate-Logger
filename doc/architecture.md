# Architecture

`flutter_isolate_logger` is designed to be non-blocking and performant, ensuring that logging operations do not interfere with the main UI thread (Isolate).

## Isolate Model

Dart applications run in a single-threaded event loop. Heavy I/O operations, like writing to a file or making network requests, can cause frame drops (jank) if performed synchronously or if they consume too much CPU time on the main isolate.

To solve this, `flutter_isolate_logger` uses a dedicated background **Isolate**.

1. **Main Isolate**:
    * Your Flutter app runs here.
    * When you call `logger.info(...)`, the message is formatted and immediately sent to the background isolate via a `SendPort`.
    * This operation is extremely fast and non-blocking.

2. **Logger Isolate**:
    * Receives log commands (Create Worker, Log Message, Dispose).
    * Manages instances of `LoggerWorker` (e.g., `FileLoggerWorker`, `RemoteLoggerWorker`).
    * Performs the actual I/O:
        * Writing to disk.
        * Sending HTTP requests.
        * Printing to stdout.

## Components

### LogDispatcher

The `LogDispatcher` is a static class running on the main isolate. It manages the communication channel (`SendPort`) to the background isolate. It handles:

* Spawning the background isolate on initialization.
* Buffering commands if the isolate isn't ready yet.
* Sending commands to the isolate.

### LoggerWorker

`LoggerWorker` is the interface for the actual logging implementations running in the background isolate.

* `FileLoggerWorker`: Handles file I/O and rotation.
* `RemoteLoggerWorker`: Handles HTTP requests and batching.
* `ConsoleLoggerWorker`: Handles `print`.

### Communication Protocol

Communication happens via `WorkerCommand` objects:

* `CreateWorkerCommand`: Instructs the isolate to create a new worker instance with specific configuration.
* `LogMessageCommand`: Sends a log string to a specific worker.
* `DisposeWorkerCommand`: Cleans up a worker.
