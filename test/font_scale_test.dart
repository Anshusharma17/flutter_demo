import 'package:flutter_test/flutter_test.dart';
import 'package:pulsetrack/core/theme/theme_controller.dart';

void main() {
  group('FontScale.fromSystemScale buckets', () {
    test('maps continuous scale to discrete buckets', () {
      expect(FontScale.fromSystemScale(0.80), FontScale.small);
      expect(FontScale.fromSystemScale(1.00), FontScale.normal);
      expect(FontScale.fromSystemScale(1.30), FontScale.large);
      expect(FontScale.fromSystemScale(2.00), FontScale.extraLarge);
    });

    test('boundaries', () {
      expect(FontScale.fromSystemScale(0.94), FontScale.small);
      expect(FontScale.fromSystemScale(0.95), FontScale.normal);
      expect(FontScale.fromSystemScale(1.14), FontScale.normal);
      expect(FontScale.fromSystemScale(1.15), FontScale.large);
      expect(FontScale.fromSystemScale(1.45), FontScale.extraLarge);
    });
  });

  test('isLarge only for large / extraLarge', () {
    expect(FontScale.small.isLarge, isFalse);
    expect(FontScale.normal.isLarge, isFalse);
    expect(FontScale.large.isLarge, isTrue);
    expect(FontScale.extraLarge.isLarge, isTrue);
  });

  test('textScaleFactor values', () {
    expect(FontScale.normal.textScaleFactor, 1.0);
    expect(FontScale.extraLarge.textScaleFactor, greaterThan(1.0));
  });
}
