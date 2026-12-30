import 'package:flutter/material.dart';

import '../../../app/kaya_theme.dart';

class TimeoutCountdownOverlay extends StatelessWidget {
  const TimeoutCountdownOverlay({
    required this.remainingSeconds,
    required this.remainingFraction,
    required this.onDismiss,
    super.key,
  });

  final int remainingSeconds;
  final double remainingFraction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KayaColors.ink.withValues(alpha: 0.64),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 194,
              height: 194,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: KayaColors.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: CircularProgressIndicator(
                          value: remainingFraction,
                          strokeWidth: 7,
                          strokeCap: StrokeCap.round,
                          color: KayaColors.orange,
                          backgroundColor: KayaColors.blueSoft,
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(scale: animation, child: child),
                      ),
                      child: Text(
                        '$remainingSeconds',
                        key: ValueKey(remainingSeconds),
                        style: const TextStyle(
                          color: KayaColors.ink,
                          fontSize: 64,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.tonalIcon(
              key: const ValueKey('dismiss-timeout-overlay'),
              onPressed: onDismiss,
              icon: const Icon(Icons.visibility_off_outlined),
              label: const Text('DISMISS'),
              style: FilledButton.styleFrom(
                foregroundColor: KayaColors.ink,
                backgroundColor: KayaColors.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
