import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';
import '../localization/app_localizations_en.dart';

extension ContextExtension on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();
}
