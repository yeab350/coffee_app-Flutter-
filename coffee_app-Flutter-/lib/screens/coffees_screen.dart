import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/cart.dart';
import '../models/coffee.dart';
import '../widgets/coffee_background.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/glass_panel.dart';
import 'custom_order_screen.dart';

class RoastProfile {
  const RoastProfile({required this.id, required this.label, required this.blurb, required this.extraCostPerKg});

  final String id;
  final String label;
  final String blurb;
  final double extraCostPerKg;
}

const roastProfiles = <RoastProfile>[
  RoastProfile(
    id: 'green',
    label: 'As Is (Green Beans)',
    blurb: 'Ship unroasted so you can run your own profile.',
    extraCostPerKg: 0,
  ),
  RoastProfile(
    id: 'roasted',
    label: 'Roasted',
    blurb: 'We roast to order with small-batch standards.',
    extraCostPerKg: 400,
  ),
  RoastProfile(
    id: 'roasted-ground',
    label: 'Roasted & Ground',
    blurb: 'Freshly ground to your brew method for maximum aromatics.',
    extraCostPerKg: 600,
  ),
];

const bagSizeOptions = <double>[0.25, 0.5, 0.75, 1.0, 1.5, 2.0];

String _formatKg(double kg) {
  final g = (kg * 1000).round();
  if (g % 1000 == 0) return '${(g / 1000).toStringAsFixed(0)} kg';
  return '$g g';
}

String _formatEtb(num value) {
  final normalized = value.toDouble();
  final text = normalized % 1 == 0 ? normalized.toStringAsFixed(0) : normalized.toStringAsFixed(2);
  return 'ETB $text';
}

class CoffeesScreen extends StatefulWidget {
  const CoffeesScreen({super.key, required this.cart, this.enableVideoBackground = true});

  final CartModel cart;
  final bool enableVideoBackground;

  @override
  State<CoffeesScreen> createState() => _CoffeesScreenState();
}

class _CoffeesScreenState extends State<CoffeesScreen> {
  final Map<String, double> _qtyByCoffeeId = {};

  static const _coffeePlaceholderSvg = 'assets/branding/coffee-placeholder.svg';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
      children: [
        FadeSlideIn(
          delay: const Duration(milliseconds: 40),
          child: GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('From farm to cup', style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                Text(
                  'Abyssinia Coffee',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Text(
                  'Head to the coffees catalog to browse micro-lots, build a custom blend by percentage, and choose it as-is, roasted, or roasted & ground.',
                  style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FadeSlideIn(
          delay: const Duration(milliseconds: 80),
          child: GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Custom order', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'Create a blend by percentage (must total 100%), choose total kilograms and bag size, then pick the roast profile.',
                  style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final added = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => CoffeeBackground(
                            enableVideo: widget.enableVideoBackground,
                            child: CustomOrderScreen(cart: widget.cart),
                          ),
                        ),
                      );
                      if (!mounted) return;
                      if (added == true) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added custom order to cart (${widget.cart.count})')),
                        );
                      }
                    },
                    child: const Text('Build a custom order'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Coffees',
          subtitle: 'Browse our Ethiopian lineup and add bags to your cart.',
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 720 ? 2 : 1;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                // Fixed height avoids RenderFlex overflows on smaller screens.
                mainAxisExtent: crossAxisCount == 1 ? 540 : 510,
              ),
              itemCount: initialCoffeeCatalog.length,
              itemBuilder: (context, index) {
                final coffee = initialCoffeeCatalog[index];
                final qty = _qtyByCoffeeId[coffee.id] ?? 1.0;

                return FadeSlideIn(
                  delay: Duration(milliseconds: 20 + min(10, index) * 40),
                  child: GlassPanel(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: AspectRatio(
                            aspectRatio: 16 / 10,
                            child: Image.asset(
                              coffee.assetImagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return ColoredBox(
                                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      _coffeePlaceholderSvg,
                                      width: 96,
                                      height: 96,
                                      colorFilter: ColorFilter.mode(
                                        scheme.onSurfaceVariant.withValues(alpha: 0.9),
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Pill(text: coffee.process),
                            _Pill(text: coffee.region),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(coffee.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(coffee.story, maxLines: 3, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.3)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: coffee.flavorNotes.map((n) => _NoteChip(text: n)).toList(),
                        ),
                        const Spacer(),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(coffee.altitude, style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                                Text('${_formatEtb(coffee.pricePerKg)} / kg', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Quantity', style: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                                DropdownButton<double>(
                                  value: qty,
                                  items: bagSizeOptions
                                      .map((v) => DropdownMenuItem(value: v, child: Text(_formatKg(v))))
                                      .toList(),
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setState(() {
                                      _qtyByCoffeeId[coffee.id] = value;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => _addSingleToCart(coffee: coffee, bagSizeKg: qty),
                            child: const Text('Add to cart'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _addSingleToCart({required Coffee coffee, required double bagSizeKg}) async {
    final selected = await showModalBottomSheet<RoastProfile>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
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
                    'How should we prepare this bag?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  ...roastProfiles.map(
                    (p) {
                      final unitPrice = coffee.pricePerKg + p.extraCostPerKg;
                      final price = unitPrice * bagSizeKg;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(14),
                            side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          ),
                          onPressed: () => Navigator.of(context).pop(p),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.label, style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text(p.blurb, style: TextStyle(color: scheme.onSurfaceVariant)),
                              const SizedBox(height: 8),
                              Text(_formatEtb(price), style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ],
              );
            },
          ),
        );
      },
    );

    if (!mounted || selected == null) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    final id = '${coffee.id}-$now-${Random().nextInt(9999)}';
    final unitPrice = coffee.pricePerKg + selected.extraCostPerKg;
    final price = unitPrice * bagSizeKg;

    widget.cart.add(
      CartItem(
        id: id,
        createdAt: now,
        roastId: selected.id,
        roastLabel: selected.label,
        bagSizeKg: bagSizeKg,
        blend: [CartBlend(coffeeId: coffee.id, name: coffee.name, weightKg: bagSizeKg)],
        price: price,
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added to cart (${widget.cart.count})')),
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
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.50),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class _NoteChip extends StatelessWidget {
  const _NoteChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      ),
      child: Text(text, style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600, fontSize: 12)),
    );
  }
}
