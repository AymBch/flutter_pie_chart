import 'dart:math' as math;
import 'dart:ui';

/// Slices start at 12 o'clock and run clockwise.
const double pieStartAngle = -math.pi / 2;

const double _fullTurn = 2 * math.pi;

/// Angles of one slice, in radians.
class SliceAngles {
  const SliceAngles(this.start, this.sweep);

  final double start;
  final double sweep;

  double get mid => start + sweep / 2;
}

/// Angles for each value, in order. Empty when the values sum to zero.
///
/// [reveal] scales the whole chart, from 0 (nothing) to 1 (full circle).
List<SliceAngles> sliceAngles(List<double> values, {double reveal = 1}) {
  final total = values.fold<double>(0, (sum, v) => sum + v);
  if (total <= 0) return const [];
  var start = pieStartAngle;
  final slices = <SliceAngles>[];
  for (final value in values) {
    final sweep = value / total * _fullTurn * reveal;
    slices.add(SliceAngles(start, sweep));
    start += sweep;
  }
  return slices;
}

/// Where the pie sits inside a square of [size].
///
/// The pie leaves a margin so a popped-out or outlined slice stays inside.
class PieLayout {
  PieLayout(Size size, double holeRadius)
      : center = size.center(Offset.zero),
        outerRadius = size.shortestSide / 2,
        radius = size.shortestSide / 2 * 0.9,
        innerRadius = size.shortestSide / 2 * 0.9 * holeRadius;

  final Offset center;

  /// Half the widget's side: nothing is drawn beyond it.
  final double outerRadius;

  /// Radius of the slices.
  final double radius;

  /// Radius of the donut hole, 0 for a full pie.
  final double innerRadius;

  /// How far a popped-out slice moves from the center.
  double get popOutOffset => outerRadius * 0.06;

  double get outlineWidth => outerRadius * 0.03;

  /// Radius of the outline's center line, between the pie and the edge.
  double get outlineRadius => radius + outerRadius * 0.05;
}

/// Index of the slice under [point], or null for the hole or outside.
int? sliceAt(Offset point, PieLayout layout, List<SliceAngles> slices) {
  final delta = point - layout.center;
  final distance = delta.distance;
  if (distance > layout.outerRadius || distance < layout.innerRadius) {
    return null;
  }
  final angle = _normalize(delta.direction - pieStartAngle);
  for (var i = 0; i < slices.length; i++) {
    final start = slices[i].start - pieStartAngle;
    if (angle >= start && angle < start + slices[i].sweep) return i;
  }
  return null;
}

double _normalize(double angle) {
  final a = angle % _fullTurn;
  return a < 0 ? a + _fullTurn : a;
}

/// Outline of one slice: a wedge, or a ring segment when [innerRadius] > 0.
Path slicePath(
  Offset center,
  double radius,
  double innerRadius,
  SliceAngles slice,
) {
  if (slice.sweep >= _fullTurn - 1e-6) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    if (innerRadius > 0) {
      path.addOval(Rect.fromCircle(center: center, radius: innerRadius));
    }
    return path;
  }
  final path = Path()
    ..arcTo(Rect.fromCircle(center: center, radius: radius), slice.start,
        slice.sweep, true);
  if (innerRadius > 0) {
    path.arcTo(Rect.fromCircle(center: center, radius: innerRadius),
        slice.start + slice.sweep, -slice.sweep, false);
  } else {
    path.lineTo(center.dx, center.dy);
  }
  return path..close();
}
