import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_strings.dart';
import 'screens/home_screen.dart';
import 'services/app_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/app_scope.dart';

class KerekasztalApp extends StatelessWidget {
  const KerekasztalApp({super.key, required this.controller});

  final AppController controller;

  /// Uses the device language if it is supported, English otherwise.
  static Locale resolveLocale(List<Locale>? deviceLocales) {
    for (final device in deviceLocales ?? const <Locale>[]) {
      for (final supported in AppStrings.supportedLocales) {
        if (supported.languageCode == device.languageCode) return supported;
      }
    }
    return const Locale('en');
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (context) => AppStrings.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: controller.locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeListResolutionCallback: (locales, _) => resolveLocale(locales),
          // The design is dark only.
          theme: buildAppTheme(),
          themeMode: ThemeMode.dark,
          home: const HomeScreen(),
          builder: (context, child) => PhoneFrame(child: child!),
        ),
      ),
    );
  }
}

/// Keeps the app phone-sized in wide browser windows (desktop, tablet in
/// landscape): the game is designed for a phone held upright.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  static const double maxWidth = 480;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF050506),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxWidth),
          child: ClipRect(child: child),
        ),
      ),
    );
  }
}
