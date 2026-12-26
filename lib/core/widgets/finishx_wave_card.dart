import 'package:flutter/material.dart';
import '../theme/finishx_colors.dart';

enum FinishXWaveVariant { emerald, oceanTeal }

/// Signature FinishX glowing hero card with subtle bottom-right silk-wave sweep
/// and Kinetic Mint border glow matching the production UI screenshots.
class FinishXWaveCard extends StatelessWidget {
  const FinishXWaveCard({
    super.key,
    required this.child,
    this.variant = FinishXWaveVariant.emerald,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.onTap,
  });

  final Widget child;
  final FinishXWaveVariant variant;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final colors = variant == FinishXWaveVariant.emerald
        ? const [
            Color(0xFF195343),
            Color(0xFF0D3027),
            Color(0xFF08211C),
          ]
        : const [
            Color(0xFF113F58),
            Color(0xFF0D3835),
            Color(0xFF0A2420),
          ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.42),
          width: 1.15,
        ),
        boxShadow: [
          BoxShadow(
            color: FinishXColors.kineticMint.withValues(alpha: 0.12),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: CustomPaint(
          painter: _SilkWavePainter(variant: variant),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _SilkWavePainter extends CustomPainter {
  const _SilkWavePainter({required this.variant});

  final FinishXWaveVariant variant;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft top-right radial highlight
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.75, -0.75),
        radius: 0.9,
        colors: [
          FinishXColors.kineticMint.withValues(alpha: 0.18),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    // Bottom-right silk wave 1
    final wave1 = Path()
      ..moveTo(w * 0.25, h)
      ..quadraticBezierTo(w * 0.62, h * 0.72, w, h * 0.48)
      ..lineTo(w, h)
      ..close();

    final wave1Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          FinishXColors.kineticMint.withValues(alpha: 0.04),
          FinishXColors.kineticMint.withValues(alpha: 0.22),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(wave1, wave1Paint);

    // Bottom-right silk wave 2 (brighter ridge)
    final wave2 = Path()
      ..moveTo(w * 0.42, h)
      ..quadraticBezierTo(w * 0.74, h * 0.78, w, h * 0.64)
      ..lineTo(w, h)
      ..close();

    final wave2Paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: [
          Colors.transparent,
          FinishXColors.kineticMint.withValues(alpha: 0.26),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(wave2, wave2Paint);
  }

  @override
  bool shouldRepaint(covariant _SilkWavePainter oldDelegate) =>
      oldDelegate.variant != variant;
}
