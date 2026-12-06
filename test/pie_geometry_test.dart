import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_pie_chart/src/pie_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sliceAngles', () {
    test('lays out many slices end to end with no gaps or overlaps', () {
      final slices = sliceAngles([1, 2, 3, 4, 5, 6]);

      expect(slices.first.start, pieStartAngle);
      for (var i = 1; i < slices.length; i++) {
        expect(slices[i].start,
            moreOrLessEquals(slices[i - 1].start + slices[i - 1].sweep));
      }
      final total = slices.fold<double>(0, (sum, s) => sum + s.sweep);
      expect(total, moreOrLessEquals(2 * math.pi));
    });

    test('sizes each slice by its share of the total', () {
      final slices = sliceAngles([1, 3]);

      expect(slices[0].sweep, moreOrLessEquals(math.pi / 2));
      expect(slices[1].sweep, moreOrLessEquals(3 * math.pi / 2));
    });

    test('is empty when values sum to zero', () {
      expect(sliceAngles([]), isEmpty);
      expect(sliceAngles([0, 0]), isEmpty);
    });

    test('reveal scales the whole circle', () {
      final slices = sliceAngles([1, 1], reveal: 0.5);

      expect(slices[0].sweep + slices[1].sweep, moreOrLessEquals(math.pi));
    });
  });

  group('sliceAt', () {
    final layout = PieLayout(const Size(200, 200), 0.5);
    final center = layout.center;
    // Four equal slices clockwise from 12 o'clock.
    final slices = sliceAngles([1, 1, 1, 1]);

    Offset at(double angle, double distance) =>
        center + Offset.fromDirection(angle, distance);

    test('finds the slice in each quarter', () {
      expect(sliceAt(at(-math.pi / 4, 70), layout, slices), 0);
      expect(sliceAt(at(math.pi / 4, 70), layout, slices), 1);
      expect(sliceAt(at(3 * math.pi / 4, 70), layout, slices), 2);
      expect(sliceAt(at(-3 * math.pi / 4, 70), layout, slices), 3);
    });

    test('ignores the hole and points outside the chart', () {
      expect(sliceAt(center, layout, slices), isNull);
      expect(sliceAt(at(0, layout.innerRadius - 1), layout, slices), isNull);
      expect(sliceAt(at(0, layout.outerRadius + 1), layout, slices), isNull);
    });

    test('skips zero-sized slices', () {
      final withEmpty = sliceAngles([1, 0, 1]);

      expect(sliceAt(at(math.pi / 2 - 0.01, 70), layout, withEmpty), 0);
      expect(sliceAt(at(math.pi / 2 + 0.01, 70), layout, withEmpty), 2);
    });
  });
}
