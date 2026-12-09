import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/tokens.dart';

/// 液态玻璃表面

class TFGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final double blurSigma;

  /// 色调层不透明度
  final double tintAlpha;
  final Color? tintColor;
  final Border? border;

  const TFGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.blurSigma = 16,
    this.tintAlpha = 0.72,
    this.tintColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = (tintColor ?? scheme.surface).withValues(alpha: tintAlpha);
    return ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            border:
                border ??
                Border.all(
                  color: scheme.outlineVariant.withValues(
                    alpha: TFAlpha.hairline,
                  ),
                ),
          ),
          child: child,
        ),
      ),
    );
  }
}
