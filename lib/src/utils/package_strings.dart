/*
 * Copyright (c) 2022 Simform Solutions
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be
 * included in all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */

import 'dart:ui' show Locale;

import 'chat_view_locale.dart';

/// The strings ChatView and ChatList show, in the current locale.
///
/// The strings follow the app's locale: with
/// `addLocaleObject('es', ChatViewLocale(today: 'Hoy', ...))` and
/// `MaterialApp(locale: Locale('es'))`, the chat shows "Hoy" instead of
/// "Today", with no [setLocale] call. Call [setLocale] to pick a locale by hand.
class PackageStrings {
  static final Map<String, ChatViewLocale> _localeObjects = {
    'en': ChatViewLocale.en,
  };

  static String _currentLocale = 'en';

  /// Whether the strings follow the app's locale, see [followAppLocale].
  /// Off once [setLocale] picks a locale by hand.
  static bool _followsAppLocale = true;

  /// Set the current locale for the package strings (e.g., 'en', 'es').
  ///
  /// The strings then stop following the app's locale.
  static void setLocale(String locale) {
    _followsAppLocale = false;
    assert(
      _localeObjects.containsKey(locale),
      'Locale "$locale" not found. Please add it using PackageStrings.addLocaleObject("$locale", ChatViewLocale(...)) before setting.',
    );
    if (_localeObjects.containsKey(locale)) {
      _currentLocale = locale;
    }
  }

  /// Uses the added locale that matches the app's [locale], first by its full
  /// tag (`pt-BR`), then by its language (`pt`). Called by `ChatView` and
  /// `ChatList` with the locale of their `Localizations`.
  ///
  /// Does nothing after [setLocale] was called, or when no added locale
  /// matches.
  static void followAppLocale(Locale? locale) {
    if (!_followsAppLocale || locale == null) return;
    for (final key in [locale.toLanguageTag(), locale.languageCode]) {
      if (_localeObjects.containsKey(key)) {
        _currentLocale = key;
        return;
      }
    }
  }

  /// Allow developers to add or override locales at runtime using a class
  static void addLocaleObject(String locale, ChatViewLocale localeObj) {
    _localeObjects[locale] = localeObj;
  }

  static ChatViewLocale get currentLocale =>
      _localeObjects[_currentLocale] ?? ChatViewLocale.en;
}
