import 'package:flutter/widgets.dart';
import 'package:flutter_pie_chart/flutter_pie_chart.dart';
import 'package:flutter_test/flutter_test.dart';

const _pies = [
  Pie(color: Color(0xFFFF0000), value: 1, label: 'Red'),
  Pie(color: Color(0xFF00FF00), value: 1, label: 'Green'),
  Pie(color: Color(0xFF0000FF), value: 1, label: 'Blue'),
  Pie(color: Color(0xFFFFFF00), value: 1, label: 'Yellow'),
];

/// A 200x200 chart in the top-left corner, so its center is (100, 100).
Widget _chart(FlutterPieChart chart) => Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox.square(dimension: 200, child: chart),
      ),
    );

void main() {
  testWidgets('tapping a slice reports its index', (tester) async {
    final taps = <int>[];
    await tester
        .pumpWidget(_chart(FlutterPieChart(pies: _pies, onSelected: taps.add)));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(150, 50)); // top right
    await tester.tapAt(const Offset(150, 150)); // bottom right
    await tester.tapAt(const Offset(50, 150)); // bottom left
    await tester.tapAt(const Offset(50, 50)); // top left

    expect(taps, [0, 1, 2, 3]);
  });

  testWidgets('taps in the donut hole are ignored', (tester) async {
    final taps = <int>[];
    await tester.pumpWidget(_chart(FlutterPieChart(
      pies: _pies,
      holeRadius: 0.5,
      onSelected: taps.add,
    )));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(105, 95));

    expect(taps, isEmpty);
  });

  testWidgets('shows the center widget in the hole', (tester) async {
    await tester.pumpWidget(_chart(const FlutterPieChart(
      pies: _pies,
      holeRadius: 0.6,
      center: Text('Total'),
    )));

    expect(find.text('Total'), findsOneWidget);
  });

  testWidgets('disposes its animation when removed mid-animation',
      (tester) async {
    await tester.pumpWidget(_chart(const FlutterPieChart(pies: _pies)));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pumpWidget(const SizedBox());

    // A leaked ticker would fail the test here.
    expect(tester.takeException(), isNull);
  });

  testWidgets('animates to new values instead of jumping', (tester) async {
    await tester.pumpWidget(_chart(const FlutterPieChart(pies: _pies)));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_chart(const FlutterPieChart(pies: [
      Pie(color: Color(0xFFFF0000), value: 3),
      Pie(color: Color(0xFF00FF00), value: 1),
    ])));

    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('draws an empty ring for empty or all-zero pies', (tester) async {
    await tester.pumpWidget(_chart(const FlutterPieChart(pies: [])));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_chart(const FlutterPieChart(
        pies: [Pie(color: Color(0xFFFF0000), value: 0)])));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('asserts when selected is out of range', (tester) async {
    await tester
        .pumpWidget(_chart(const FlutterPieChart(pies: _pies, selected: 4)));

    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('announces each slice with its label and percentage',
      (tester) async {
    final handle = tester.ensureSemantics();
    final taps = <int>[];
    await tester.pumpWidget(_chart(FlutterPieChart(
      pies: _pies,
      selected: 1,
      onSelected: taps.add,
    )));
    await tester.pumpAndSettle();

    expect(find.semantics.byLabel('Red, 25%'), findsOne);
    expect(
      find.semantics.byLabel('Green, 25%').evaluate().single,
      matchesSemantics(
        label: 'Green, 25%',
        isSelected: true,
        hasSelectedState: true,
        isButton: true,
        hasTapAction: true,
      ),
    );

    tester.semantics.tap(find.semantics.byLabel('Blue, 25%'));
    expect(taps, [2]);
    handle.dispose();
  });
}
