import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import 'pie_geometry.dart';
import 'selected_style.dart';

/// Paints the slices of one animation frame.
class FlutterPieChartPainter extends CustomPainter {
  FlutterPieChartPainter({
    required this.colors,
    required this.values,
    required this.reveal,
    required this.selected,
    required this.selectedStyle,
    required this.holeRadius,
    required this.emptyColor,
    required this.labels,
    required this.targetValues,
    required this.textDirection,
    this.onSelected,
  });

  /// Colors and values drawn this frame. Both lists have the same length.
  final List<Color> colors;
  final List<double> values;

  /// Fraction of the circle drawn, for the intro animation.
  final double reveal;

  final int? selected;
  final PieSelectedStyle selectedStyle;
  final double holeRadius;
  final Color emptyColor;

  /// Semantics read the final values, not the in-between frames.
  final List<String?> labels;
  final List<double> targetValues;
  final TextDirection textDirection;
  final ValueChanged<int>? onSelected;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = PieLayout(size, holeRadius);
    final slices = sliceAngles(values, reveal: reveal);
    final paint = Paint()..style = PaintingStyle.fill;

    if (slices.isEmpty) {
      paint.color = emptyColor;
      canvas.drawPath(
        slicePath(layout.center, layout.radius, layout.innerRadius,
            const SliceAngles(pieStartAngle, 2 * math.pi)),
        paint,
      );
      return;
    }

    for (var i = 0; i < slices.length; i++) {
      if (i == selected && selectedStyle == PieSelectedStyle.popOut) continue;
      paint.color = colors[i];
      canvas.drawPath(
        slicePath(layout.center, layout.radius, layout.innerRadius, slices[i]),
        paint,
      );
    }

    final index = selected;
    if (index == null || index >= slices.length) return;
    final slice = slices[index];
    paint.color = colors[index];
    switch (selectedStyle) {
      case PieSelectedStyle.popOut:
        final center = layout.center +
            Offset.fromDirection(slice.mid, layout.popOutOffset);
        canvas.drawPath(
          slicePath(center, layout.radius, layout.innerRadius, slice),
          paint,
        );
      case PieSelectedStyle.outline:
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = layout.outlineWidth
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: layout.center, radius: layout.outlineRadius),
          slice.start,
          slice.sweep,
          false,
          paint,
        );
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) {
        final layout = PieLayout(size, holeRadius);
        final slices = sliceAngles(targetValues);
        final total = targetValues.fold<double>(0, (sum, v) => sum + v);
        final onSelected = this.onSelected;
        return [
          for (var i = 0; i < slices.length; i++)
            if (targetValues[i] > 0)
              CustomPainterSemantics(
                key: ValueKey<int>(i),
                rect: slicePath(layout.center, layout.radius,
                        layout.innerRadius, slices[i])
                    .getBounds(),
                properties: SemanticsProperties(
                  label: '${labels[i] ?? 'Slice ${i + 1}'}, '
                      '${(targetValues[i] / total * 100).round()}%',
                  textDirection: textDirection,
                  selected: i == selected,
                  button: onSelected != null,
                  onTap: onSelected == null ? null : () => onSelected(i),
                ),
              ),
        ];
      };

  @override
  bool shouldRepaint(FlutterPieChartPainter oldDelegate) =>
      oldDelegate.reveal != reveal ||
      oldDelegate.selected != selected ||
      oldDelegate.selectedStyle != selectedStyle ||
      oldDelegate.holeRadius != holeRadius ||
      oldDelegate.emptyColor != emptyColor ||
      !listEquals(oldDelegate.values, values) ||
      !listEquals(oldDelegate.colors, colors);

  @override
  bool shouldRebuildSemantics(FlutterPieChartPainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.holeRadius != holeRadius ||
      oldDelegate.textDirection != textDirection ||
      (oldDelegate.onSelected == null) != (onSelected == null) ||
      !listEquals(oldDelegate.labels, labels) ||
      !listEquals(oldDelegate.targetValues, targetValues);
}
