import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory/themes/app_colors.dart';
import 'package:inventory/themes/app_theme.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectAA(String name, Color foreground, Color background) {
  final ratio = _contrast(foreground, background);
  expect(
    ratio,
    greaterThanOrEqualTo(4.5),
    reason: '$name contrast is ${ratio.toStringAsFixed(2)}:1',
  );
}

void _expectNonText(String name, Color foreground, Color background) {
  final ratio = _contrast(foreground, background);
  expect(
    ratio,
    greaterThanOrEqualTo(3.0),
    reason: '$name contrast is ${ratio.toStringAsFixed(2)}:1',
  );
}

void main() {
  group('semantic color tokens meet WCAG AA', () {
    test('light theme', () {
      const c = AppColors.light;
      const page = Color(0xFFF3F7F5);
      _expectAA('onSurface on surface', c.onSurface, c.surface);
      _expectAA('muted on surface', c.muted, c.surface);
      _expectAA('muted on page', c.muted, page);
      _expectAA('accent on surface', c.accent, c.surface);
      _expectAA('accent on accentSurface', c.accent, c.accentSurface);
      _expectAA('accent on page', c.accent, page);
      _expectAA('success on successSurface', c.success, c.successSurface);
      _expectAA('warning on warningSurface', c.warning, c.warningSurface);
      _expectAA('danger on dangerSurface', c.danger, c.dangerSurface);
      _expectAA('info on infoSurface', c.info, c.infoSurface);
      _expectAA('success on surface', c.success, c.surface);
      _expectAA('warning on surface', c.warning, c.surface);
      _expectAA('danger on surface', c.danger, c.surface);
      _expectAA('info on surface', c.info, c.surface);
    });

    test('dark theme', () {
      const c = AppColors.dark;
      const page = Color(0xFF0B1311);
      _expectAA('onSurface on surface', c.onSurface, c.surface);
      _expectAA('muted on surface', c.muted, c.surface);
      _expectAA('muted on page', c.muted, page);
      _expectAA('accent on surface', c.accent, c.surface);
      _expectAA('accent on accentSurface', c.accent, c.accentSurface);
      _expectAA('accent on page', c.accent, page);
      _expectAA('success on successSurface', c.success, c.successSurface);
      _expectAA('warning on warningSurface', c.warning, c.warningSurface);
      _expectAA('danger on dangerSurface', c.danger, c.dangerSurface);
      _expectAA('info on infoSurface', c.info, c.infoSurface);
      _expectAA('success on surface', c.success, c.surface);
      _expectAA('warning on surface', c.warning, c.surface);
      _expectAA('danger on surface', c.danger, c.surface);
      _expectAA('info on surface', c.info, c.surface);
    });
  });

  group('input borders meet WCAG 1.4.11 non-text contrast', () {
    test('light theme', () {
      const c = AppColors.light;
      _expectNonText('inputBorder on surface', c.inputBorder, c.surface);
      _expectNonText(
        'inputBorder on page',
        c.inputBorder,
        const Color(0xFFF3F7F5),
      );
    });

    test('dark theme', () {
      const c = AppColors.dark;
      _expectNonText('inputBorder on surface', c.inputBorder, c.surface);
      _expectNonText(
        'inputBorder on input fill',
        c.inputBorder,
        const Color(0xFF2F4542),
      );
    });
  });

  group('button themes distinguish disabled state', () {
    for (final entry in {
      'light': InventoryTheme.theme,
      'dark': InventoryTheme.darkTheme,
    }.entries) {
      test('${entry.key} filled and outlined buttons', () {
        final theme = entry.value;
        final filled = theme.filledButtonTheme.style!;
        final enabledBg = filled.backgroundColor!.resolve({});
        final disabledBg = filled.backgroundColor!.resolve({
          WidgetState.disabled,
        });
        final disabledFg = filled.foregroundColor!.resolve({
          WidgetState.disabled,
        });
        expect(disabledBg, isNot(enabledBg));
        expect(disabledFg, isNotNull);
        expect(disabledFg, isNot(Colors.white));

        final outlined = theme.outlinedButtonTheme.style!;
        final outlinedEnabledFg = outlined.foregroundColor!.resolve({});
        final outlinedDisabledFg = outlined.foregroundColor!.resolve({
          WidgetState.disabled,
        });
        final outlinedDisabledBg = outlined.backgroundColor!.resolve({
          WidgetState.disabled,
        });
        expect(outlinedDisabledFg, isNot(outlinedEnabledFg));
        expect(outlinedDisabledBg, isNot(Colors.transparent));
      });
    }
  });

  test('no UI text style uses a literal font size below 12', () {
    final offenders = <String>[];
    final pattern = RegExp(r'fontSize:\s*([0-9]+(?:\.[0-9]+)?)');
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll('\\', '/');
      if (path.contains('/l10n/') || path.startsWith('lib/services/')) {
        continue;
      }
      if (path.endsWith('pdf_report_generator.dart')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.startsWith('//')) continue;
        for (final match in pattern.allMatches(line)) {
          final size = double.parse(match.group(1)!);
          if (size < 12) {
            offenders.add('$path:${i + 1}: $line');
          }
        }
      }
    }
    expect(offenders, isEmpty);
  });
}
