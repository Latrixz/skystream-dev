import 'package:flutter_test/flutter_test.dart';
import 'package:skystream/shared/perf/lite_graphics.dart';

void main() {
  test('Auto treats a computer with few cores or little memory as slow', () {
    expect(LiteGraphics.slowComputer(cores: 4, ramMb: 16384), isTrue);
    expect(LiteGraphics.slowComputer(cores: 8, ramMb: 4096), isTrue);
    expect(LiteGraphics.slowComputer(cores: 8, ramMb: 7900), isFalse);
    expect(LiteGraphics.slowComputer(cores: 12, ramMb: 16384), isFalse);
    expect(LiteGraphics.slowComputer(cores: 8), isFalse);
  });
}
