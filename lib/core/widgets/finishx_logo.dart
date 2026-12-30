import 'package:flutter/material.dart';
import '../theme/finishx_colors.dart';
import '../theme/finishx_typography.dart';

/// Official FinishX Symbol & Wordmark.
///
/// Uses the official FinishX gradient emerald-to-mint arrow X mark
/// (`assets/images/finishx_logo.png`) globally across the application.
class FinishXLogo extends StatelessWidget {
  const FinishXLogo({
    super.key,
    this.symbolSize = 36,
    this.fontSize = 24,
    this.showWordmark = true,
    this.showTagline = false,
    this.onDarkBackground = false,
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
    final symbol = FinishXSymbol(size: symbolSize, inverted: onDarkBackground);

    if (!showWordmark) return symbol;

    final primaryTextColor = onDarkBackground
        ? FinishXColors.pureSurface
        : FinishXColors.forestInk;
    final accentColor = onDarkBackground
        ? FinishXColors.kineticMint
        : FinishXColors.deepSpruce;

    final wordmark = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: axis == Axis.vertical
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: FinishXTypography.headingFont,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              height: 1.05,
              color: primaryTextColor,
            ),
            children: [
              const TextSpan(text: 'Finish'),
              TextSpan(
                text: 'X',
                style: TextStyle(
                  color: onDarkBackground
                      ? FinishXColors.kineticMint
                      : accentColor,
                ),
              ),
            ],
          ),
        ),
        if (showTagline) ...[
          const SizedBox(height: 4),
          Text(
            'ONE JOURNEY. FULL FOCUS.',
            style: TextStyle(
              fontFamily: FinishXTypography.bodyFont,
              fontSize: (fontSize * 0.42).clamp(9.5, 12.0),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
              color: onDarkBackground
                  ? FinishXColors.softSage.withValues(alpha: 0.85)
                  : FinishXColors.carbonSecondary,
            ),
          ),
        ],
      ],
    );

    if (axis == Axis.vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          symbol,
          SizedBox(height: symbolSize * 0.24),
          wordmark,
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        symbol,
        SizedBox(width: symbolSize * 0.26),
        wordmark,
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
        color: inverted
            ? const Color(0xFF09221C)
            : FinishXColors.forestInk,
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
