import 'dart:ui';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

/// Returns the closest locale tag that the `intl` package has formatting data
/// for.
///
/// The `intl` package only ships date/number formatting data for a fixed set
/// of locales. Passing an unsupported tag (e.g. `mi` for Māori) to
/// `DateFormat`, `NumberFormat` or `Intl.defaultLocale` throws
/// `Invalid locale "mi"`. This resolves [locale] to a supported variant,
/// falling back to `en_US` when no data exists at all.
String intlSupportedLocaleTag(Locale locale) {
  final tag = locale.toLanguageTag();
  return Intl.verifiedLocale(tag, DateFormat.localeExists, onFailure: (_) => 'en_US') ?? 'en_US';
}

/// Returns a locale that the Flutter framework can actually localize.
///
/// Flutter's bundled Material/Widgets/Cupertino localizations only cover a
/// fixed set of languages (e.g. `mi` Māori is not among them), so a
/// [MaterialApp] running with such a locale fails to provide
/// `MaterialLocalizations` and crashes when any Material widget builds. This
/// resolves [locale] to a framework-supported one, falling back to `en`.
///
/// App translations are unaffected: they are loaded by EasyLocalization's own
/// localization delegate, which keeps using the app locale.
Locale flutterSupportedLocale(Locale locale) {
  final supported =
      GlobalMaterialLocalizations.delegate.isSupported(locale) &&
      GlobalWidgetsLocalizations.delegate.isSupported(locale) &&
      GlobalCupertinoLocalizations.delegate.isSupported(locale);
  return supported ? locale : const Locale('en');
}
