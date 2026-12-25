import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:touchfish_client/utils/image_cache_budget.dart';
import 'package:touchfish_client/widgets/optimized_image.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('resolve maps platforms to bounded image cache budgets', () {
    expect(
      TfImageCacheBudget.resolve(
        isWeb: false,
        platform: TargetPlatform.android,
      ),
      same(TfImageCacheBudget.mobile),
    );
    expect(
      TfImageCacheBudget.resolve(isWeb: false, platform: TargetPlatform.iOS),
      same(TfImageCacheBudget.mobile),
    );
    expect(
      TfImageCacheBudget.resolve(
        isWeb: false,
        platform: TargetPlatform.windows,
      ),
      same(TfImageCacheBudget.desktop),
    );
    expect(
      TfImageCacheBudget.resolve(isWeb: false, platform: TargetPlatform.macOS),
      same(TfImageCacheBudget.desktop),
    );
    expect(
      TfImageCacheBudget.resolve(
        isWeb: false,
        platform: TargetPlatform.linux,
      ),
      same(TfImageCacheBudget.desktop),
    );
    expect(
      TfImageCacheBudget.resolve(isWeb: true, platform: TargetPlatform.android),
      same(TfImageCacheBudget.web),
    );
  });

  test('apply caps the global image cache and trims on memory pressure', () {
    final cache = PaintingBinding.instance.imageCache;
    final previousSize = cache.maximumSize;
    final previousBytes = cache.maximumSizeBytes;
    addTearDown(() {
      cache.maximumSize = previousSize;
      cache.maximumSizeBytes = previousBytes;
    });

    final applied = TfImageCacheBudget.apply();
    expect(cache.maximumSize, applied.maxEntries);
    expect(cache.maximumSizeBytes, applied.maxBytes);

    TfImageCacheBudget.trimOnMemoryPressure();
    expect(cache.currentSizeBytes, 0);
    expect(cache.liveImageCount, 0);
  });

  test('imageDecodeSize clamps oversized decodes to the max edge', () {
    final normal = imageDecodeSize(2, width: 300, height: 200);
    expect(normal.width, 600);
    expect(normal.height, 400);

    final huge = imageDecodeSize(4, width: 3000, height: 1000);
    expect(huge.width, kMaxImageDecodeEdge);
    expect(huge.height, 4000);
  });
}
