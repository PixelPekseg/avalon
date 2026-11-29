import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import 'app_scope.dart';

/// The current language code in a thin frame; tapping it opens the list of
/// languages. Used on the home screen and in the game header.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key, this.compact = false});

  /// Less room around the badge, for headers that hold several buttons.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final current = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<Locale>(
      tooltip: s.language,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 8, vertical: 8),
        child: Container(
          padding: EdgeInsets.fromLTRB(compact ? 7 : 10, 5, compact ? 5 : 8, 5),
          decoration: BoxDecoration(
            color: AppColors.panel.withValues(alpha: 0.6),
            border: Border.all(color: AppColors.lineStrong),
          ),
          child: Text(
            current.toUpperCase(),
            style: AppText.display(13, color: AppColors.steelLight, spacing: 2),
          ),
        ),
      ),
      onSelected: (locale) => AppScope.read(context).setLocale(locale),
      itemBuilder: (context) => [
        for (final locale in AppStrings.supportedLocales)
          CheckedPopupMenuItem<Locale>(
            value: locale,
            checked: locale.languageCode == current,
            child: Text(AppStrings.forLocale(locale).languageName),
          ),
      ],
    );
  }
}
