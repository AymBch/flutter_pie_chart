# flutter_pie_chart

An animated pie and donut chart for Flutter.

- Sweeps in on first build, and animates smoothly when the values change.
- Tap a slice to select it. The selected slice pops out or gets an outline.
- Donut mode, with any widget in the hole.
- Screen readers announce each slice with its name and percentage.
- No dependencies besides Flutter.

<p>
  <img src="https://raw.githubusercontent.com/AymBch/flutter_pie_chart/master/doc/screenshots/shuffle.gif" alt="Donut chart animating between values" width="300">
</p>
<p>
  <img src="https://raw.githubusercontent.com/AymBch/flutter_pie_chart/master/doc/screenshots/donut-pop-out.png" alt="Donut chart with the selected slice popped out" width="260">
  <img src="https://raw.githubusercontent.com/AymBch/flutter_pie_chart/master/doc/screenshots/pie-outline.png" alt="Pie chart with the selected slice outlined" width="260">
</p>

## Install

```sh
flutter pub add flutter_pie_chart
```

Requires Dart 3.4 and Flutter 3.22 or later.

## Usage

Each `Pie` is one slice. Slices are sized by their share of the total, so
values can be counts, amounts or percentages.

```dart
import 'package:flutter_pie_chart/flutter_pie_chart.dart';

const pies = [
  Pie(color: Color(0xFFFF6262), value: 8, label: 'Rent'),
  Pie(color: Color(0xFFFF9494), value: 3, label: 'Food'),
  Pie(color: Color(0xFFFFDCDC), value: 8, label: 'Savings'),
];

FlutterPieChart(pies: pies)
```

The chart is square and takes the width it is given. Wrap it in a `SizedBox`
or `ConstrainedBox` to size it.

### Selecting a slice

`selected` is the index of the highlighted slice. `onSelected` is called when
a slice is tapped. The chart does not change the selection by itself, so
store it in your state:

```dart
int? selected;

FlutterPieChart(
  pies: pies,
  selected: selected,
  onSelected: (index) => setState(() => selected = index),
  selectedStyle: PieSelectedStyle.popOut, // or PieSelectedStyle.outline
)
```

### Donut

`holeRadius` is the size of the hole as a fraction of the radius, from 0 (a
full pie) to 0.9. `center` is shown inside the hole.

```dart
FlutterPieChart(
  pies: pies,
  holeRadius: 0.6,
  center: const Text('Total: 19'),
)
```

### Animation

The chart sweeps in when it first appears. When you rebuild it with new
`pies`, each slice animates from its old size and color to the new one.
Slices that are added grow from zero, and slices that are removed shrink to
zero.

```dart
FlutterPieChart(
  pies: pies,
  animationDuration: const Duration(milliseconds: 500),
  curve: Curves.easeOutCubic,
)
```

Use `Duration.zero` to turn the animation off.

### Legend

The chart draws no text. To add a legend, build it from the same list:

```dart
Wrap(
  spacing: 12,
  children: [
    for (final pie in pies)
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 12, height: 12, color: pie.color),
          const SizedBox(width: 4),
          Text(pie.label ?? ''),
        ],
      ),
  ],
)
```

### Accessibility

Each slice is announced as "label, percentage", for example "Rent, 42%".
Slices without a `label` are announced as "Slice 1", "Slice 2" and so on.
When `onSelected` is set, screen reader users can select a slice too.

### Empty data

An empty list, or slices that are all 0, draw a ring in `emptyColor` (light
grey by default). Negative values and an out-of-range `selected` fail an
assert in debug builds.

## Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `pies` | required | The slices, drawn clockwise from 12 o'clock. |
| `selected` | `null` | Index of the highlighted slice. |
| `onSelected` | `null` | Called with a slice's index when it is tapped. |
| `selectedStyle` | `popOut` | `PieSelectedStyle.popOut` or `PieSelectedStyle.outline`. |
| `holeRadius` | `0` | Donut hole size, from 0 to 0.9 of the radius. |
| `center` | `null` | Widget shown in the donut hole. |
| `emptyColor` | light grey | Color of the ring when there is no data. |
| `animationDuration` | 800 ms | Length of the sweep-in and of value transitions. |
| `curve` | `easeOutCubic` | Easing of the sweep-in and of value transitions. |

## Example

The [example](example/lib/main.dart) app shows tap-to-select, the donut
with a center label, both selected styles, a legend and animated values.

## Upgrading from 0.0.1

See the [changelog](CHANGELOG.md). In short: rename `proportion` to
`value`, and use `color` and `value` instead of `getColor` and
`getPercentage`.
