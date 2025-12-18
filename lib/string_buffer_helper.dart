/// A helper class for building strings with indentation support.
class IndentingStringBuffer {
  final StringBuffer _buffer = StringBuffer();
  final int _spacesPerIndent;
  int _currentIndent = 0;

  IndentingStringBuffer({int spacesPerIndent = 2})
    : _spacesPerIndent = spacesPerIndent;

  /// Increase indentation level
  void indent() => _currentIndent++;

  /// Decrease indentation level
  void outdent() {
    if (_currentIndent > 0) _currentIndent--;
  }

  /// Write a line with automatic indentation
  void writeLine(String line) {
    final indentStr = ' ' * (_spacesPerIndent * _currentIndent);
    _buffer.write('$indentStr$line\n');
  }

  /// Write a block of multiple lines with automatic indentation
  void writeBlock(String block) {
    final indentStr = ' ' * (_spacesPerIndent * _currentIndent);
    final lines = block.split('\n');

    for (final line in lines) {
      _buffer.write('$indentStr$line\n');
    }
  }

  /// Write raw content without indentation
  void writeRaw(String content) {
    _buffer.write(content);
  }

  /// Write a newline
  void newLine() {
    _buffer.write('\n');
  }

  @override
  String toString() => _buffer.toString();
}
