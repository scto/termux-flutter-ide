import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Supported app languages; English is the fallback for every other device language.
const supportedAppLocales = [Locale('en'), Locale('de')];

/// Picks German or English from [locale]; any other language falls back to English.
Locale resolveAppLocale(Locale? locale) =>
    locale?.languageCode == 'de' ? const Locale('de') : const Locale('en');

Locale? _override;

/// Forces a language (e.g. from settings or tests); `null` follows the device again.
void setAppLocale(Locale? locale) => _override = locale;

/// Current translations, usable without a [BuildContext] (services, notifiers, dialogs).
///
/// Follows the device language unless [setAppLocale] set an override.
AppLocalizations get l10n => lookupAppLocalizations(
      resolveAppLocale(_override ?? PlatformDispatcher.instance.locale),
    );

/// Translations from the widget tree (`context.l10n`).
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
