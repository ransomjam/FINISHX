import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/finishx_colors.dart';

/// Displays a user's profile picture from either a remote URL (e.g. Google
/// photoUrl) or a base64 `data:image/...` URI, falling back cleanly to initials.
class FinishXUserAvatar extends StatelessWidget {
  const FinishXUserAvatar({
    super.key,
    required this.initials,
    this.avatarUrl,
    this.radius = 18,
    this.highlightCurrentUser = false,
  });

  final String initials;
  final String? avatarUrl;
  final double radius;
  final bool highlightCurrentUser;

  Uint8List? _decodeDataUri(String raw) {
    final commaIdx = raw.indexOf(',');
    if (commaIdx < 0) return null;
    try {
      return base64Decode(raw.substring(commaIdx + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl?.trim();
    final bgColor = highlightCurrentUser
        ? FinishXColors.kineticMint
        : FinishXColors.cardSurfaceLight;
    final fgColor = highlightCurrentUser
        ? FinishXColors.darkBg
        : FinishXColors.kineticMint;

    Widget fallback() => Center(
      child: Text(
        initials,
        style: TextStyle(
          fontSize: (radius * 0.68).clamp(10, 22),
          fontWeight: FontWeight.w800,
          color: fgColor,
        ),
      ),
    );

    Widget child = fallback();
    if (url != null && url.isNotEmpty) {
      if (url.startsWith('data:image/')) {
        final bytes = _decodeDataUri(url);
        if (bytes != null && bytes.isNotEmpty) {
          child = Image.memory(
            bytes,
            width: radius * 2,
            height: radius * 2,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => fallback(),
          );
        }
      } else if (url.startsWith('http://') || url.startsWith('https://')) {
        child = Image.network(
          url,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        );
      }
    }

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
