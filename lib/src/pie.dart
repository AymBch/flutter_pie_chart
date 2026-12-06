import 'package:flutter/widgets.dart';

/// One slice of a `FlutterPieChart`.
///
/// Slices are sized by their share of the sum of all [value]s.
@immutable
class Pie {
  /// Creates a slice. [value] must not be negative.
  const Pie({required this.color, required this.value, this.label})
      : assert(value >= 0, 'A pie value must not be negative.');

  /// Fill color of the slice.
  final Color color;

  /// Size of the slice relative to the other slices. Must not be negative.
  final double value;

  /// Name of the slice, read by screen readers. It is not drawn.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is Pie &&
      other.color == color &&
      other.value == value &&
      other.label == label;

  @override
  int get hashCode => Object.hash(color, value, label);

  @override
  String toString() => 'Pie(color: $color, value: $value, label: $label)';
}
