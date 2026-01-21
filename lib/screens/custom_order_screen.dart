import 'dart:math';

import 'package:flutter/material.dart';

import '../models/cart.dart';
import '../models/coffee.dart';
import '../widgets/glass_panel.dart';
import 'coffees_screen.dart';

String _formatKg(double kg) {
  final g = (kg * 1000).round();
  if (g % 1000 == 0) return '${(g / 1000).toStringAsFixed(0)} kg';
  return '$g g';
}

String _formatEtb(num value) {
  final normalized = value.toDouble();
  final text = normalized % 1 == 0
      ? normalized.toStringAsFixed(0)
      : normalized.toStringAsFixed(2);
  return 'ETB $text';
}

class BlendRow {
  BlendRow({required this.id, required this.coffeeId, required this.percent});

  final String id;
  final String coffeeId;
  final double percent;

  BlendRow copyWith({String? coffeeId, double? percent}) {
    return BlendRow(
      id: id,
      coffeeId: coffeeId ?? this.coffeeId,
      percent: percent ?? this.percent,
    );
  }
}

class CustomOrderScreen extends StatefulWidget {
  const CustomOrderScreen({super.key, required this.cart});

  final CartModel cart;

  @override
  State<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends State<CustomOrderScreen> {
  final _rng = Random();

  double _totalKg = 1.0;
  double _bagSizeKg = 0.25;

  late List<BlendRow> _rows;

  @override
  void initState() {
    super.initState();
    final first = initialCoffeeCatalog.first;
    final second = initialCoffeeCatalog.length > 1
        ? initialCoffeeCatalog[1]
        : first;
    _rows = [
      BlendRow(id: _id(), coffeeId: first.id, percent: 60),
      BlendRow(id: _id(), coffeeId: second.id, percent: 40),
    ];
  }

  String _id() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_rng.nextInt(9999)}';

  double get _totalPercent =>
      _rows.fold<double>(0, (sum, row) => sum + row.percent);

  double get _remainingPercent => 100 - _totalPercent;

  bool get _bagCountIsExact {
    final count = _totalKg / _bagSizeKg;
    return (count - count.roundToDouble()).abs() < 1e-6;
  }

  int get _bagCountRounded => (_totalKg / _bagSizeKg).round();

  double get _estimatedBasePrice {
    final byId = {for (final c in initialCoffeeCatalog) c.id: c};
    double total = 0;
    for (final row in _rows) {
      final coffee = byId[row.coffeeId];
      if (coffee == null) continue;
      final ratio = row.percent / 100.0;
      total += coffee.pricePerKg * ratio * _totalKg;
    }
    return total;
  }

  void _addRow() {
    final coffee = initialCoffeeCatalog.first;
    setState(() {
      _rows = [..._rows, BlendRow(id: _id(), coffeeId: coffee.id, percent: 0)];
    });
  }

  void _removeRow(String id) {
    setState(() {
      _rows = _rows.where((r) => r.id != id).toList();
    });
  }

  void _updateRow(String id, BlendRow next) {
    setState(() {
      _rows = _rows.map((r) => r.id == id ? next : r).toList();
    });
  }

  Future<void> _finish() async {
    final scheme = Theme.of(context).colorScheme;

    if (_rows.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add at least one coffee.')));
      return;
    }

    if (_totalKg <= 0 || _bagSizeKg <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid order size.')),
      );
      return;
    }

    if ((_totalPercent - 100).abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Blend must total 100%. Remaining: ${_remainingPercent.toStringAsFixed(0)}%',
          ),
        ),
      );
      return;
    }

    if (!_bagCountIsExact) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The math won’t add up. Adjust total kg or bag size.'),
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<RoastProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            minChildSize: 0.45,
            maxChildSize: 0.95,
            builder: (context, controller) {
              return ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                children: [
                  Text(
                    'How should we prepare this custom blend?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...roastProfiles.map((p) {
                    final unitPrice =
                        _estimatedBasePrice / _totalKg + p.extraCostPerKg;
                    final price = unitPrice * _totalKg;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(14),
                          side: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.6),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(p),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.blurb,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatEtb(price),
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    if (!mounted || selected == null) return;

    final byId = {for (final c in initialCoffeeCatalog) c.id: c};
    final blend = <CartBlend>[];

    for (final row in _rows) {
      final coffee = byId[row.coffeeId];
      if (coffee == null) continue;
      final weightKg = (row.percent / 100.0) * _totalKg;
      blend.add(
        CartBlend(coffeeId: coffee.id, name: coffee.name, weightKg: weightKg),
      );
    }

    final createdAt = DateTime.now().millisecondsSinceEpoch;
    final id = 'custom-$createdAt-${_rng.nextInt(9999)}';

    // Estimate: base + roast surcharge per kg.
    final price = _estimatedBasePrice + (selected.extraCostPerKg * _totalKg);

    widget.cart.add(
      CartItem(
        id: id,
        createdAt: createdAt,
        roastId: selected.id,
        roastLabel: selected.label,
        bagSizeKg: _bagSizeKg,
        blend: blend,
        price: price,
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Custom order')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
          children: [
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Build your order by percentage, choose total kilograms and a bag size.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: _totalKg.toStringAsFixed(2),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Total (kg)',
                          ),
                          onChanged: (v) {
                            final next = double.tryParse(v);
                            if (next == null) return;
                            setState(() => _totalKg = max(0.25, next));
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<double>(
                          initialValue: _bagSizeKg,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Bag size',
                          ),
                          items: bagSizeOptions
                              .map(
                                (v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(
                                    _formatKg(v),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v == null) return;
                            setState(() => _bagSizeKg = v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          (_bagCountIsExact
                                  ? scheme.surfaceContainerHighest
                                  : scheme.errorContainer)
                              .withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      _bagCountIsExact
                          ? '${_totalKg.toStringAsFixed(2)} kg = $_bagCountRounded × ${_formatKg(_bagSizeKg)} bags'
                          : 'The math won’t add up. Try a different total or bag size.',
                      style: TextStyle(
                        color: _bagCountIsExact
                            ? scheme.onSurface
                            : scheme.onErrorContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(
              title: 'Blend',
              subtitle:
                  'Total must equal 100%. Remaining: ${_remainingPercent.toStringAsFixed(0)}%',
            ),
            const SizedBox(height: 10),
            ..._rows.map((row) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassPanel(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Coffee',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: row.coffeeId,
                        isExpanded: true,
                        decoration: const InputDecoration(isDense: true),
                        items: initialCoffeeCatalog
                            .map(
                              (c) => DropdownMenuItem(
                                value: c.id,
                                child: Text(
                                  c.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v == null) return;
                          _updateRow(row.id, row.copyWith(coffeeId: v));
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Percent (%)',
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        initialValue: row.percent.toStringAsFixed(0),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(isDense: true),
                        onChanged: (v) {
                          final next = double.tryParse(v) ?? 0;
                          _updateRow(
                            row.id,
                            row.copyWith(percent: max(0, min(100, next))),
                          );
                        },
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _rows.length <= 1
                              ? null
                              : () => _removeRow(row.id),
                          child: const Text('Remove'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _addRow,
                child: const Text('Add another coffee'),
              ),
            ),
            const SizedBox(height: 8),
            GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estimated base: ${_formatEtb(_estimatedBasePrice)}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Preparation: choose after finishing',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _finish,
                      child: const Text('Finish custom order'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}
