## 0.1.0

A rewrite with fixes, new features and a cleaner API. It has breaking changes.

### Breaking changes

- Requires Dart 3.4 and Flutter 3.22 or later.
- `Pie(proportion:)` is now `Pie(value:)`, and `Pie` is `const`. The `getColor` and `getPercentage` getters are removed: use `color` and `value`.
- `FlutterPieChart.selected` is now optional (`int?`). Leave it out to highlight no slice.
- `FlutterPieChartPainter` is no longer exported.
- Slices now start at 12 o'clock instead of 3 o'clock.

### Fixes

- Charts with 4 or more slices no longer draw overlapping slices.
- The animation is disposed with the widget, so removing the chart no longer leaks a ticker.
- The selected slice is drawn inside the widget instead of spilling over its edges.
- Changes to `animationDuration` and `pies` are now picked up after the first build.
- An empty list, or slices that are all 0, draw an empty ring instead of failing.

### New

- Tap to select: `onSelected` reports the tapped slice's index.
- Donut charts with `holeRadius`, and a `center` widget shown in the hole.
- `selectedStyle`: `PieSelectedStyle.popOut` (default) or `PieSelectedStyle.outline`.
- Changing `pies` animates from the old values to the new ones. Set the easing with `curve`.
- Screen readers announce each slice with its `label` and percentage, and can select it.
- `emptyColor` for the ring drawn when there is no data.

## 0.0.1

- The initial release of the Flutter Pie Chart package.
