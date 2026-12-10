library;

import 'package:flutter/material.dart' show Brightness, Color, ColorScheme;
import 'package:material_color_utilities/material_color_utilities.dart' show Hct;

/// 彩度下限/上限
const double _kMinTint = 1.5;
const double _kMaxTint = 4.0;

/// 用种子色重写 [scheme] 的中性色阶梯
ColorScheme tfSeedPaper(
  ColorScheme scheme,
  Color seedColor,
  Brightness brightness,
) {
  final seed = Hct.fromInt(seedColor.toARGB32());

  // 近灰种子
  final hasHue = seed.chroma >= 5;
  final hue = hasHue ? seed.hue : 0.0;
  final tint = hasHue
      ? (seed.chroma / 16).clamp(_kMinTint, _kMaxTint).toDouble()
      : 0.0;

  Color shade(double tone, [double tintScale = 1]) => Color(
    Hct.from(hue, (tint * tintScale).clamp(0, 8).toDouble(), tone).toInt(),
  );

  final isDark = brightness == Brightness.dark;

  return scheme.copyWith(
    surface: shade(isDark ? 7.5 : 97.5, 0.7),
    surfaceDim: shade(isDark ? 5 : 87),
    surfaceBright: shade(isDark ? 25 : 99, 0.5),
    surfaceContainerLowest: shade(isDark ? 4 : 100, 0.3),
    surfaceContainerLow: shade(isDark ? 11 : 96),
    surfaceContainer: shade(isDark ? 14 : 93),
    surfaceContainerHigh: shade(isDark ? 19 : 90),
    surfaceContainerHighest: shade(isDark ? 24 : 87),

    // 前景
    //比 M3 默认收一点
    onSurface: shade(isDark ? 93 : 12, 1.1),
    onSurfaceVariant: shade(isDark ? 80 : 32, 1.25),
    outline: shade(isDark ? 62 : 52, 1.4),
    outlineVariant: shade(isDark ? 32 : 84, 1.2),

    // 反向（snackbar / tooltip）
    // 沿用同一色相
    inverseSurface: shade(isDark ? 92 : 22),
    onInverseSurface: shade(isDark ? 18 : 96, 0.8),
    shadow: shade(isDark ? 2 : 14, 1.5),
    scrim: shade(isDark ? 2 : 8, 1.5),
  );
}
