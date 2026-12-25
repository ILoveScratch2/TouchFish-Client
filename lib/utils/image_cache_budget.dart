import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

// 全局图片内存缓存
class TfImageCacheBudget {
  final int maxBytes;
  final int maxEntries;

  const TfImageCacheBudget({
    required this.maxBytes,
    required this.maxEntries,
  });

  /// Android / iOS：64 MB / 200 张
  static const TfImageCacheBudget mobile = TfImageCacheBudget(
    maxBytes: 64 * 1024 * 1024,
    maxEntries: 200,
  );

  /// Windows / macOS / Linux：160 MB / 400 张
  static const TfImageCacheBudget desktop = TfImageCacheBudget(
    maxBytes: 160 * 1024 * 1024,
    maxEntries: 400,
  );

  /// Web：128 MB / 300 张
  static const TfImageCacheBudget web = TfImageCacheBudget(
    maxBytes: 128 * 1024 * 1024,
    maxEntries: 300,
  );

  /// 按运行平台解析预算
  static TfImageCacheBudget resolve({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb) return web;
    switch (platform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return mobile;
      case TargetPlatform.windows:
      case TargetPlatform.macOS:
      case TargetPlatform.linux:
        return desktop;
      case TargetPlatform.fuchsia:
        return mobile;
    }
  }

  /// 当前运行环境的预算
  static TfImageCacheBudget get current =>
      resolve(isWeb: kIsWeb, platform: defaultTargetPlatform);

  /// 应用全局图片缓存上限
  static TfImageCacheBudget apply() {
    final budget = current;
    final cache = PaintingBinding.instance.imageCache;
    cache.maximumSizeBytes = budget.maxBytes;
    cache.maximumSize = budget.maxEntries;
    return budget;
  }

  /// 系统内存压力 / 退到后台时释放解码
  static void trimOnMemoryPressure() {
    final cache = PaintingBinding.instance.imageCache;
    cache.clear();
    cache.clearLiveImages();
  }
}
