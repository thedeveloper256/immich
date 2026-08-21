import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/utils/locale_helpers.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
  });

  group('intlSupportedLocaleTag', () {
    test('returns the tag for fully supported locales', () {
      expect(intlSupportedLocaleTag(const Locale('en')), 'en');
      expect(intlSupportedLocaleTag(const Locale('en', 'US')), 'en_US');
      expect(intlSupportedLocaleTag(const Locale('de')), 'de');
      expect(intlSupportedLocaleTag(const Locale('pt', 'BR')), 'pt_BR');
      expect(intlSupportedLocaleTag(const Locale('nb', 'NO')), 'nb');
    });

    test('resolves to the language when the region/script variant is missing', () {
      expect(intlSupportedLocaleTag(const Locale('zh')), 'zh');
      expect(intlSupportedLocaleTag(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans')), 'zh');
      expect(intlSupportedLocaleTag(const Locale.fromSubtags(languageCode: 'sr', scriptCode: 'Cyrl')), 'sr');
    });

    test('falls back to en_US for locales the intl package has no data for', () {
      expect(intlSupportedLocaleTag(const Locale('mi')), 'en_US'); // Māori
      expect(intlSupportedLocaleTag(const Locale('kab')), 'en_US'); // Kabyle
      expect(intlSupportedLocaleTag(const Locale('kxm')), 'en_US'); // Northern Khmer
      expect(intlSupportedLocaleTag(const Locale('lmo')), 'en_US'); // Lombard
      expect(intlSupportedLocaleTag(const Locale('swg')), 'en_US'); // Swabian
      expect(
        intlSupportedLocaleTag(const Locale.fromSubtags(languageCode: 'yue', scriptCode: 'Hant')),
        'en_US',
      ); // Cantonese
    });

    test('formatting does not throw when the device locale is unsupported', () {
      Intl.defaultLocale = intlSupportedLocaleTag(const Locale('mi'));
      final formatter = DateFormat('HH:mm:ss.SSS');
      expect(() => formatter.format(DateTime(2026, 8, 21, 16, 5, 12)), returnsNormally);
    });
  });

  group('flutterSupportedLocale', () {
    test('keeps locales the Flutter framework can localize', () {
      expect(flutterSupportedLocale(const Locale('en')), const Locale('en'));
      expect(flutterSupportedLocale(const Locale('de')), const Locale('de'));
      expect(flutterSupportedLocale(const Locale('pt', 'BR')), const Locale('pt', 'BR'));
    });

    test('falls back to en for locales the Flutter framework cannot localize', () {
      expect(flutterSupportedLocale(const Locale('mi')), const Locale('en')); // Māori
      expect(flutterSupportedLocale(const Locale('kab')), const Locale('en'));
      expect(flutterSupportedLocale(const Locale('yue')), const Locale('en'));
    });
  });
}
