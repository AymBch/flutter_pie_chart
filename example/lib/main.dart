import 'dart:math' as math;

import 'package:flutter_pie_chart/flutter_pie_chart.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_pie_chart example',
      theme: ThemeData(colorSchemeSeed: const Color(0xFFFF6262)),
      debugShowCheckedModeBanner: false,
      home: const ExamplePage(),
    );
  }
}

class ExamplePage extends StatefulWidget {
  const ExamplePage({super.key});

  @override
  State<ExamplePage> createState() => _ExamplePageState();
}

class _ExamplePageState extends State<ExamplePage> {
  static const _colors = [
    Color(0xFFFF6262),
    Color(0xFFFF9494),
    Color(0xFFFFC2C2),
    Color(0xFF8E7DBE),
    Color(0xFF6CB4C9),
  ];
  static const _labels = ['Rent', 'Food', 'Transport', 'Fun', 'Savings'];

  final _random = math.Random();
  List<Pie> _pies = [
    for (var i = 0; i < _labels.length; i++)
      Pie(color: _colors[i], value: (i + 2) * 10, label: _labels[i]),
  ];
  int? _selected = 0;
  bool _donut = true;
  PieSelectedStyle _style = PieSelectedStyle.popOut;

  void _shuffleValues() {
    setState(() {
      _pies = [
        for (final pie in _pies)
          Pie(
            color: pie.color,
            value: 10 + _random.nextInt(50).toDouble(),
            label: pie.label,
          ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _pies.fold<double>(0, (sum, pie) => sum + pie.value);
    final selected = _selected;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('flutter_pie_chart')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: FlutterPieChart(
                pies: _pies,
                selected: selected,
                onSelected: (index) => setState(() {
                  _selected = index == _selected ? null : index;
                }),
                selectedStyle: _style,
                holeRadius: _donut ? 0.6 : 0,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected == null ? 'Total' : _pies[selected].label!,
                      style: textTheme.labelLarge,
                    ),
                    Text(
                      selected == null
                          ? total.round().toString()
                          : _pies[selected].value.round().toString(),
                      style: textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _Legend(
            pies: _pies,
            selected: selected,
            onTap: (index) => setState(() => _selected = index),
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('Donut'),
            value: _donut,
            onChanged: (value) => setState(() => _donut = value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SegmentedButton<PieSelectedStyle>(
              segments: const [
                ButtonSegment(
                  value: PieSelectedStyle.popOut,
                  label: Text('Pop out'),
                ),
                ButtonSegment(
                  value: PieSelectedStyle.outline,
                  label: Text('Outline'),
                ),
              ],
              selected: {_style},
              onSelectionChanged: (styles) =>
                  setState(() => _style = styles.single),
            ),
          ),
          FilledButton.icon(
            onPressed: _shuffleValues,
            icon: const Icon(Icons.shuffle),
            label: const Text('Shuffle values'),
          ),
        ],
      ),
    );
  }
}

/// A legend built from the same list of pies as the chart.
class _Legend extends StatelessWidget {
  const _Legend({
    required this.pies,
    required this.selected,
    required this.onTap,
  });

  final List<Pie> pies;
  final int? selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < pies.length; i++)
          ChoiceChip(
            avatar: CircleAvatar(backgroundColor: pies[i].color),
            label: Text(pies[i].label ?? 'Slice ${i + 1}'),
            selected: i == selected,
            onSelected: (_) => onTap(i),
          ),
      ],
    );
  }
}
