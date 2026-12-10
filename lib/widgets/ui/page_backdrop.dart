import 'package:flutter/material.dart';

import '../../models/app_state.dart';
import 'glass_surface.dart';

/// 整页叠加层的模糊强度
const double kPageBackdropBlur = 18;

/// 整页叠加层的表面色不透明度
const double kPageBackdropTint = 0.6;

Color tfGlassFill(Color color, {double alpha = 0.45}) =>
    AppState.instance.hasBackgroundImage
    ? color.withValues(alpha: alpha)
    : color;

/// 背景图模式下的整页叠加层
class TFPageBackdrop extends StatelessWidget {
  /// 需要被承托的页面
  final Widget child;

  /// 本页使用的模糊强度
  final double blurSigma;

  const TFPageBackdrop({
    super.key,
    required this.child,
    this.blurSigma = kPageBackdropBlur,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppState.instance.hasBackgroundImage) return child;
    return TFGlassSurface(
      blurSigma: blurSigma,
      tintColor: Theme.of(context).colorScheme.surface,
      tintAlpha: kPageBackdropTint,
      border: const Border(),
      child: child,
    );
  }
}
