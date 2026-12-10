import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_color_utilities/material_color_utilities.dart' show Hct;
import 'package:touchfish_client/theme/app_theme.dart';
import 'package:touchfish_client/theme/seed_paper.dart';

/// 种子色染中性面
ColorScheme _build(Color seed, Brightness brightness) => tfSeedPaper(
  ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
  seed,
  brightness,
);

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

int _red(Color c) => (c.toARGB32() >> 16) & 0xFF;
int _green(Color c) => (c.toARGB32() >> 8) & 0xFF;
int _blue(Color c) => c.toARGB32() & 0xFF;

void main() {
  group('light mode surface hierarchy', () {
    test('light mode: surface is lighter than all container layers, progressively darker', () {
      final scheme = _build(Colors.indigo, Brightness.light);
      double l(Color c) => c.computeLuminance();

      expect(l(scheme.surface), greaterThan(l(scheme.surfaceContainerLow)));
      expect(l(scheme.surfaceContainerLow), greaterThan(l(scheme.surfaceContainer)));
      expect(
        l(scheme.surfaceContainer),
        greaterThan(l(scheme.surfaceContainerHigh)),
      );
      expect(
        l(scheme.surfaceContainerHigh),
        greaterThan(l(scheme.surfaceContainerHighest)),
      );
      expect(
        l(scheme.surfaceContainerLowest),
        greaterThanOrEqualTo(l(scheme.surface)),
        reason: 'surfaceContainerLowest should not be darker than the base surface, ensuring proper visual hierarchy',
      );
    });

    test('dark mode: surface is darker than all container layers, progressively lighter', () {
      final scheme = _build(Colors.indigo, Brightness.dark);
      double l(Color c) => c.computeLuminance();

      expect(l(scheme.surface), lessThan(l(scheme.surfaceContainerLow)));
      expect(
        l(scheme.surfaceContainerLow),
        lessThan(l(scheme.surfaceContainerHighest)),
      );
      expect(l(scheme.surface), lessThan(Color(0xFF202020).computeLuminance()));
    });
  });

  group('surface follows seed hue', () {
    // The lightest tone (97.5) is nearly neutral: at 8-bit RGB the hue
    // direction is not measurable there. Assert on the deepest container
    // (tone 87), which is the tone a user actually perceives as "paper".
    test('warm seed produces a warm surface', () {
      final scheme = _build(Colors.deepOrange, Brightness.light);
      final surface = scheme.surfaceContainerHighest;
      expect(
        _red(surface),
        greaterThan(_blue(surface)),
        reason: 'A warm seed should result in a surface that is more red than blue',
      );
    });

    test('cool seed produces a cool surface', () {
      final scheme = _build(Colors.blue, Brightness.light);
      final surface = scheme.surfaceContainerHighest;
      expect(_blue(surface), greaterThan(_red(surface)));
    });

    test('near-gray seed maintains neutrality, no complementary hue', () {
      final scheme = _build(const Color(0xFF808080), Brightness.light);
      final surface = scheme.surfaceContainerHighest;
      expect((_red(surface) - _blue(surface)).abs(), lessThanOrEqualTo(2));
      expect((_red(surface) - _green(surface)).abs(), lessThanOrEqualTo(2));
    });

    test('coloring has an upper limit: saturated seeds do not turn the surface into a candy color', () {
      final scheme = _build(Colors.pinkAccent, Brightness.light);
      final chroma = Hct.fromInt(
        scheme.surfaceContainerHighest.toARGB32(),
      ).chroma;
      expect(chroma, lessThanOrEqualTo(6));
    });
  });

  group('accent colors remain unaffected', () {
    test('primary / secondary / tertiary retain seed-generated values', () {
      for (final brightness in Brightness.values) {
        final base = ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: brightness,
        );
        final ramped = tfSeedPaper(base, Colors.indigo, brightness);

        expect(ramped.primary, base.primary);
        expect(ramped.secondary, base.secondary);
        expect(ramped.tertiary, base.tertiary);
        expect(ramped.error, base.error);
        expect(ramped.primaryContainer, base.primaryContainer);
      }
    });
  });

  group('readability', () {
    for (final brightness in Brightness.values) {
      test('body text vs surface contrast should be at least 7:1 ($brightness)', () {
        final scheme = _build(Colors.indigo, brightness);
        expect(
          _contrast(scheme.onSurface, scheme.surface),
          greaterThanOrEqualTo(7),
        );
        expect(
          _contrast(scheme.onSurface, scheme.surfaceContainerHighest),
          greaterThanOrEqualTo(7),
        );
      });

      test('secondary text vs surface contrast should be at least 4.5:1 ($brightness)', () {
        final scheme = _build(Colors.indigo, brightness);
        expect(
          _contrast(scheme.onSurfaceVariant, scheme.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
    }

    test('body text remains readable on selected container (secondaryContainer)', () {
      final scheme = _build(Colors.indigo, Brightness.light);
      expect(
        _contrast(scheme.onSecondaryContainer, scheme.secondaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  test('applying the theme does not throw, and card color differs from page background', () {
    for (final brightness in Brightness.values) {
      final scheme = _build(Colors.indigo, brightness);
      final theme = TFTheme.build(
        scheme: scheme,
        fontFamily: null,
        cardOpacity: 1,
        transparentSurfaces: false,
      );

      expect(theme.cardTheme.color, isNot(theme.scaffoldBackgroundColor));
      expect(theme.colorScheme.surface, scheme.surface);
    }
  });
}
