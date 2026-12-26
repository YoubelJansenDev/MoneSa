import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:monesa/core/theme/monesa_theme.dart';
import 'package:monesa/core/utils/currency_formatter.dart';

void main() {
  test('CurrencyFormatter formats IDR and supports privacy mask', () {
    expect(CurrencyFormatter.format(275000), 'Rp 275.000');
    expect(CurrencyFormatter.format(275000, hidden: true), 'Rp •••••••');
    expect(CurrencyFormatter.formatSigned(59000, isIncome: false), '-Rp 59.000');
    expect(CurrencyFormatter.formatSigned(275000, isIncome: true), '+Rp 275.000');
  });

  test('MoneSaTheme provides dark and light ThemeExtensions', () {
    final light = MoneSaTheme.build(Brightness.light, useGoogleFonts: false);
    final dark = MoneSaTheme.build(Brightness.dark, useGoogleFonts: false);

    final lightExt = light.extension<MoneSaColors>();
    final darkExt = dark.extension<MoneSaColors>();

    expect(lightExt, isNotNull);
    expect(darkExt, isNotNull);
    expect(lightExt!.bgCanvas, isNot(equals(darkExt!.bgCanvas)));
  });
}
