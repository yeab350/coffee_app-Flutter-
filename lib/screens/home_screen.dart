import 'package:flutter/material.dart';

import '../widgets/glass_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onBrowseCoffees,
    required this.onPlaceCustomOrder,
    required this.onReviewCart,
  });

  final VoidCallback onBrowseCoffees;
  final VoidCallback onPlaceCustomOrder;
  final VoidCallback onReviewCart;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 22),
      children: [
        GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'From farm to cup',
                  style: TextStyle(color: scheme.onPrimaryContainer, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Abyssinia Coffee',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                'Discover what makes Ethiopian coffee unique—from careful cherry selection to roast profiles tuned for sweetness and clarity.\n\nHead to the coffees page to browse micro-lots, build a custom blend by percentage, and choose it as-is, roasted, or roasted & ground.',
                style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton(onPressed: onBrowseCoffees, child: const Text('Browse coffees')),
                  OutlinedButton(onPressed: onPlaceCustomOrder, child: const Text('Place a custom order')),
                  OutlinedButton(onPressed: onReviewCart, child: const Text('Review cart')),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'Types of coffee available',
          subtitle:
              'Browse our Ethiopian lineup featuring Yirgacheffe, Sidamo, Guji, Harrar, Limu, Bench Maji, and Kaffa.',
        ),
        const SizedBox(height: 10),
        _DetailsCard(title: 'Natural', body: 'Whole cherries dried for ripe fruit sweetness and a round, fuller body.'),
        const SizedBox(height: 10),
        _DetailsCard(title: 'Washed', body: 'Clean fermentation and rinsing for crisp florals, citrus lift, and tea-like clarity.'),
        const SizedBox(height: 10),
        _DetailsCard(title: 'Forest coffee', body: 'Traditionally collected from forest systems for a distinctive, heritage-driven profile.'),
        const SizedBox(height: 16),
        _SectionHeader(
          title: 'How it’s collected, roasted, and grounded',
          subtitle: 'Three steps, handled with care from farm to cup.',
        ),
        const SizedBox(height: 10),
        _DetailsCard(
          title: 'Collected',
          body:
              'Cherries are handpicked at peak ripeness, floated and sorted, then processed the same day to preserve sweetness and clean acidity.',
        ),
        const SizedBox(height: 10),
        _DetailsCard(
          title: 'Roasted',
          body:
              'We roast to order and cool quickly to lock in aromatics. Profiles are adjusted for espresso or filter so the cup stays sweet and expressive.',
        ),
        const SizedBox(height: 10),
        _DetailsCard(
          title: 'Grounded',
          body:
              'Choose whole bean or roasted & ground. If you pick ground, we match it to your brew method so extraction stays even.',
        ),
      ],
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

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          Text(body, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.35)),
        ],
      ),
    );
  }
}
