import 'package:flutter/material.dart';
import '../theme/finishx_colors.dart';
import '../theme/finishx_typography.dart';

/// Official FinishX Wordmark & Emblem.
///
/// Renders crisp "Finish" followed directly by the relatively large official
/// FinishX arrow-X logo as the "X" itself.
class FinishXLogo extends StatelessWidget {
  const FinishXLogo({
    super.key,
    this.symbolSize = 36,
    this.fontSize = 26,
    this.showWordmark = true,
    this.showTagline = false,
    this.onDarkBackground = true,
    this.axis = Axis.horizontal,
  });

  final double symbolSize;
  final double fontSize;
  final bool showWordmark;
  final bool showTagline;
  final bool onDarkBackground;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    if (!showWordmark) {
      return FinishXSymbol(size: symbolSize, inverted: onDarkBackground);
    }

    final primaryTextColor = onDarkBackground
        ? Colors.white
        : FinishXColors.forestInk;
    // Make the arrow-X logo prominently larger than the "Finish" text so it acts as the X
    final double xLogoSize = (fontSize * 1.65).clamp(symbolSize, 96.0);

    final wordmarkRow = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Finish',
          style: TextStyle(
            fontFamily: FinishXTypography.headingFont,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
            height: 1.0,
            color: primaryTextColor,
          ),
        ),
        const SizedBox(width: 2),
        Transform.translate(
          offset: Offset(0, -fontSize * 0.06),
          child: FinishXSymbol(size: xLogoSize, inverted: onDarkBackground),
        ),
      ],
    );

    if (!showTagline) {
      return wordmarkRow;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        wordmarkRow,
        const SizedBox(height: 8),
        Text(
          'ONE JOURNEY. FULL FOCUS.',
          style: TextStyle(
            fontFamily: FinishXTypography.bodyFont,
            fontSize: (fontSize * 0.38).clamp(10.0, 12.5),
            fontWeight: FontWeight.w600,
            letterSpacing: 1.8,
            color: onDarkBackground
                ? Colors.white.withValues(alpha: 0.72)
                : FinishXColors.carbonSecondary,
          ),
        ),
      ],
    );
  }
}

/// Official FinishX arrow-X emblem image.
class FinishXSymbol extends StatelessWidget {
  const FinishXSymbol({
    super.key,
    this.size = 36,
    this.inverted = false,
    this.showBadge = false,
  });

  static const String assetPath = 'assets/images/finishx_logo.png';

  final double size;
  final bool inverted;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      width: showBadge ? size * 0.68 : size,
      height: showBadge ? size * 0.68 : size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (!showBadge) {
      return SizedBox(
        width: size,
        height: size,
        child: Center(child: image),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? const Color(0xFF09221C) : FinishXColors.forestInk,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border.all(
          color: FinishXColors.kineticMint.withValues(alpha: 0.35),
          width: 1.1,
        ),
      ),
      alignment: Alignment.center,
      child: image,
    );
  }
}
