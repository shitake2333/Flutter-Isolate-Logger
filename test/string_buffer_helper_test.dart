import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_isolate_logger/string_buffer_helper.dart';

void main() {
  group('IndentingStringBuffer', () {
    test('writes raw content', () {
      final buffer = IndentingStringBuffer();
      buffer.writeRaw('Hello');
      expect(buffer.toString(), 'Hello');
    });

    test('writes line with indentation', () {
      final buffer = IndentingStringBuffer();
      buffer.indent();
      buffer.writeLine('Hello');
      expect(buffer.toString(), '  Hello\n');
    });

    test('writes block with indentation', () {
      final buffer = IndentingStringBuffer();
      buffer.indent();
      buffer.writeBlock('Hello\nWorld');
      expect(buffer.toString(), '  Hello\n  World\n');
    });

    test('handles nested indentation', () {
      final buffer = IndentingStringBuffer();
      buffer.writeLine('Level 0');
      buffer.indent();
      buffer.writeLine('Level 1');
      buffer.indent();
      buffer.writeLine('Level 2');
      buffer.outdent();
      buffer.writeLine('Level 1 again');
      buffer.outdent();
      buffer.writeLine('Level 0 again');

      expect(
        buffer.toString(),
        'Level 0\n'
        '  Level 1\n'
        '    Level 2\n'
        '  Level 1 again\n'
        'Level 0 again\n',
      );
    });

    test('custom spaces per indent', () {
      final buffer = IndentingStringBuffer(spacesPerIndent: 4);
      buffer.indent();
      buffer.writeLine('Hello');
      expect(buffer.toString(), '    Hello\n');
    });
  });
}
