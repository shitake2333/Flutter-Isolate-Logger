import 'dart:async';
import 'dart:isolate';

typedef WorkerCreator = LoggerWorker Function(Map<String, dynamic>);

/// Interface for logger workers that run in isolates.
abstract class LoggerWorker {
  /// Registry of available worker creators.
  static final Map<String, WorkerCreator> workers = {};

  /// Registers a worker creator with a unique identifier.
  /// [id] is the unique identifier for the worker type.
  /// [workerCreator] is the function that creates the worker.
  static void registerWorker<T extends LoggerWorker>(
    String id,
    WorkerCreator workerCreator,
  ) {
    if (workers.containsKey(id)) {
      throw Exception('Worker with id $id is already registered.');
    }
    workers[id] = workerCreator;
  }

  /// Unregisters a worker creator by its unique identifier.
  /// [id] is the unique identifier for the worker type.
  static void unregisterWorker(String id) {
    workers.remove(id);
  }

  /// Logs a message.
  /// [message] is the log message to be processed by the worker.
  Future<void> log(String message);

  /// Disposes of the worker, releasing any resources.
  Future<void> dispose();
}

/// Base class for worker commands.
abstract class WorkerCommand {
  /// Unique identifier for the logger.
  final String id;
  WorkerCommand(this.id);
}

/// Command to create a new worker.
class CreateWorkerCommand extends WorkerCommand {
  /// Configuration map for the worker.
  final Map<String, dynamic> config;
  CreateWorkerCommand(super.id, this.config);
}

/// Command to log a message.
class LogMessageCommand extends WorkerCommand {
  /// The log message.
  final String message;
  LogMessageCommand(super.id, this.message);
}

/// Command to dispose of a worker.
class DisposeWorkerCommand extends WorkerCommand {
  DisposeWorkerCommand(super.id);
}

/// Command to register a new worker type.
class RegisterWorkerCommand extends WorkerCommand {
  final WorkerCreator creator;
  RegisterWorkerCommand(super.id, this.creator);
}

/// Command to shutdown the isolate and dispose all workers.
class ShutdownCommand extends WorkerCommand {
  final SendPort replyPort;
  ShutdownCommand(this.replyPort) : super('shutdown');
}

/// Dispatcher to manage logger workers in an isolate.
class LogDispatcher {
  static SendPort? _sendPort;
  static Completer<void> _initCompleter = Completer<void>();
  static final List<WorkerCommand> _buffer = [];
  static bool _isInitializing = false;
  static ReceivePort? _receivePort;

  /// Initializes the dispatcher and spawns the isolate.
  static Future<void> init() async {
    if (_sendPort != null || _isInitializing) return;
    _isInitializing = true;

    _receivePort = ReceivePort();
    await Isolate.spawn(_logIsolateEntry, _receivePort!.sendPort);
    _sendPort = await _receivePort!.first;

    _isInitializing = false;
    if (!_initCompleter.isCompleted) {
      _initCompleter.complete();
    }

    // Flush buffer
    for (final command in _buffer) {
      _sendPort!.send(command);
    }
    _buffer.clear();
  }

  /// Creates a logger worker in the isolate.
  /// [id] is the unique identifier for the worker.
  /// [config] is the configuration map for the worker.
  static void createWorker(String id, Map<String, dynamic> config) {
    _send(CreateWorkerCommand(id, config));
  }

  /// Registers a worker creator in the isolate.
  /// [id] is the unique identifier for the worker type.
  /// [creator] is the function that creates the worker.
  static void registerWorker(String id, WorkerCreator creator) {
    _send(RegisterWorkerCommand(id, creator));
  }

  /// Sends a log message to the worker in the isolate.
  /// [id] is the unique identifier for the worker.
  static void log(String id, String message) {
    _send(LogMessageCommand(id, message));
  }

  /// Disposes the worker in the isolate.
  /// [id] is the unique identifier for the worker.
  static void disposeWorker(String id) {
    _send(DisposeWorkerCommand(id));
  }

  static Future<void> dispose() async {
    if (_sendPort != null) {
      final receivePort = ReceivePort();
      _sendPort!.send(ShutdownCommand(receivePort.sendPort));

      // Wait for the isolate to confirm shutdown
      await receivePort.first;
      receivePort.close();
    }

    _sendPort = null;
    _receivePort?.close();
    _receivePort = null;
    _initCompleter = Completer<void>();
  }

  static void _send(WorkerCommand command) {
    if (_sendPort == null) {
      _buffer.add(command);
      if (!_isInitializing) {
        init();
      }
    } else {
      _sendPort!.send(command);
    }
  }

  static void _logIsolateEntry(SendPort sendPort) async {
    final receivePort = ReceivePort();
    sendPort.send(receivePort.sendPort);

    final Map<String, LoggerWorker> workers = {};

    await for (final message in receivePort) {
      if (message is CreateWorkerCommand) {
        var workerCreator = LoggerWorker.workers[message.config['worker']];
        if (workerCreator != null) {
          workers[message.id] = workerCreator(message.config);
        }
      } else if (message is RegisterWorkerCommand) {
        LoggerWorker.registerWorker(message.id, message.creator);
      } else if (message is LogMessageCommand) {
        await workers[message.id]?.log(message.message);
      } else if (message is DisposeWorkerCommand) {
        await workers[message.id]?.dispose();
        workers.remove(message.id);
      } else if (message is ShutdownCommand) {
        for (var worker in workers.values) {
          await worker.dispose();
        }
        workers.clear();
        message.replyPort.send(null);
        receivePort.close();
        Isolate.current.kill();
      }
    }
  }
}
