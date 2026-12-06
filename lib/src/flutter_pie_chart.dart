import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'flutter_pie_chart_painter.dart';
import 'pie.dart';
import 'pie_geometry.dart';
import 'selected_style.dart';

/// An animated pie or donut chart.
///
/// The chart is square and as wide as its constraints allow. It sweeps in
/// on first build, and animates between old and new [pies] when they change.
class FlutterPieChart extends StatefulWidget {
  /// Creates a chart of [pies].
  ///
  /// [selected] must be null or an index in [pies], and [holeRadius] must be
  /// between 0 and 0.9.
  const FlutterPieChart({
    super.key,
    required this.pies,
    this.selected,
    this.onSelected,
    this.selectedStyle = PieSelectedStyle.popOut,
    this.holeRadius = 0,
    this.center,
    this.emptyColor = const Color(0xFFE0E0E0),
    this.animationDuration = const Duration(milliseconds: 800),
    this.curve = Curves.easeOutCubic,
  })  : assert(selected == null || selected >= 0,
            'selected must not be negative.'),
        assert(holeRadius >= 0 && holeRadius <= 0.9,
            'holeRadius must be between 0 and 0.9.');

  /// The slices, drawn clockwise from 12 o'clock.
  final List<Pie> pies;

  /// Index in [pies] of the highlighted slice, or null for none.
  final int? selected;

  /// Called with a slice's index when it is tapped.
  ///
  /// The chart does not change [selected] itself: rebuild it with the new
  /// index to move the highlight.
  final ValueChanged<int>? onSelected;

  /// How the [selected] slice is drawn.
  final PieSelectedStyle selectedStyle;

  /// Size of the donut hole as a fraction of the radius, from 0 (a full pie)
  /// to 0.9.
  final double holeRadius;

  /// Widget shown in the donut hole. Ignored when [holeRadius] is 0.
  final Widget? center;

  /// Color of the ring drawn when [pies] is empty or all values are 0.
  final Color emptyColor;

  /// Length of the sweep-in and of each transition between values.
  final Duration animationDuration;

  /// Easing of the sweep-in and of each transition between values.
  final Curve curve;

  @override
  State<FlutterPieChart> createState() => _FlutterPieChartState();
}

class _FlutterPieChartState extends State<FlutterPieChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late CurvedAnimation _animation;

  /// The frame the current animation starts from.
  late List<double> _fromValues;
  late List<Color> _fromColors;

  /// True until the first sweep-in finishes.
  bool _intro = true;

  @override
  void initState() {
    super.initState();
    _fromValues = [for (final pie in widget.pies) pie.value];
    _fromColors = [for (final pie in widget.pies) pie.color];
    _controller = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) _intro = false;
      });
    _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    _controller.forward();
  }

  @override
  void didUpdateWidget(FlutterPieChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationDuration != oldWidget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }
    if (widget.curve != oldWidget.curve) {
      _animation.dispose();
      _animation = CurvedAnimation(parent: _controller, curve: widget.curve);
    }
    // During the intro the sweep simply continues toward the new pies.
    if (!_intro && !listEquals(widget.pies, oldWidget.pies)) {
      final current = _frame(oldWidget.pies, _progress);
      _fromValues = current.values;
      _fromColors = current.colors;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Animation progress, clamped in case the curve overshoots.
  double get _progress => _animation.value.clamp(0.0, 1.0);

  /// Colors and values between [_fromValues] and [target] at [t].
  ///
  /// Slices added or removed grow from, or shrink to, zero.
  ({List<Color> colors, List<double> values}) _frame(
    List<Pie> target,
    double t,
  ) {
    final count = math.max(_fromValues.length, target.length);
    final colors = <Color>[];
    final values = <double>[];
    for (var i = 0; i < count; i++) {
      final from = i < _fromValues.length ? _fromValues[i] : 0.0;
      final to = i < target.length ? target[i].value : 0.0;
      final fromColor =
          i < _fromColors.length ? _fromColors[i] : target[i].color;
      final toColor = i < target.length ? target[i].color : fromColor;
      values.add(lerpDouble(from, to, t)!);
      colors.add(Color.lerp(fromColor, toColor, t)!);
    }
    return (colors: colors, values: values);
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.selected == null || widget.selected! < widget.pies.length,
      'selected (${widget.selected}) must be an index in pies '
      '(length ${widget.pies.length}).',
    );
    final targetValues = [for (final pie in widget.pies) pie.value];
    final labels = [for (final pie in widget.pies) pie.label];
    final textDirection = Directionality.maybeOf(context) ?? TextDirection.ltr;

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final layout = PieLayout(constraints.biggest, widget.holeRadius);

          Widget chart = AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final frame = _frame(widget.pies, _intro ? 1 : _progress);
              return CustomPaint(
                size: constraints.biggest,
                painter: FlutterPieChartPainter(
                  colors: frame.colors,
                  values: frame.values,
                  reveal: _intro ? _progress : 1,
                  selected: widget.selected,
                  selectedStyle: widget.selectedStyle,
                  holeRadius: widget.holeRadius,
                  emptyColor: widget.emptyColor,
                  labels: labels,
                  targetValues: targetValues,
                  textDirection: textDirection,
                  onSelected: widget.onSelected,
                ),
              );
            },
          );

          final onSelected = widget.onSelected;
          if (onSelected != null) {
            chart = GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (details) {
                final index = sliceAt(
                  details.localPosition,
                  layout,
                  sliceAngles(targetValues),
                );
                if (index != null) onSelected(index);
              },
              child: chart,
            );
          }

          final center = widget.center;
          if (center == null || widget.holeRadius == 0) return chart;
          // The largest square that fits inside the hole.
          return Stack(
            alignment: Alignment.center,
            children: [
              chart,
              SizedBox.square(
                dimension: layout.innerRadius * math.sqrt2,
                child: Center(child: center),
              ),
            ],
          );
        },
      ),
    );
  }
}
