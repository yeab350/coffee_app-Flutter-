import 'package:flutter/material.dart';

class CoffeeBackground extends StatelessWidget {
  const CoffeeBackground({
    super.key,
    required this.child,
    this.enableVideo = true,
  });

  final Widget child;

  /// Kept for API compatibility (video background removed for performance).
  final bool enableVideo;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base background (matches the website's light gradient feel)
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                scheme.surface,
                scheme.surfaceContainerHighest.withValues(alpha: 0.9),
              ],
            ),
          ),
        ),
        // Overlay tint + blur-ish wash (website uses teal/coral radials)
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(-0.8, -0.9),
                radius: 1.2,
                colors: [
                  scheme.primary.withValues(alpha: 0.14),
                  Colors.transparent,
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.9, -1.0),
                radius: 1.3,
                colors: [
                  scheme.secondary.withValues(alpha: 0.10),
                  Colors.transparent,
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
