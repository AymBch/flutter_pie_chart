import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the total, then a slice when its chip is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Food'));
    await tester.pumpAndSettle();

    expect(find.text('Food'), findsNWidgets(2)); // chip and chart center
    await tester.scrollUntilVisible(find.text('Shuffle values'), 200);
    await tester.tap(find.text('Shuffle values'));
    await tester.pumpAndSettle();
  });
}
