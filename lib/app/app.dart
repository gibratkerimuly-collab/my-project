import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/localization/l10n.dart';
import '../core/routing/routes.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_state.dart';

class WayfaApp extends StatelessWidget {
  const WayfaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.select<AppState, int>((s) => s.lang);
    return MaterialApp(
      title: 'WAYFA',
      debugShowCheckedModeBanner: false,
      theme: buildWayfaTheme(),
      themeMode: ThemeMode.light,
      locale: kLocales[lang],
      supportedLocales: kLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialRoute: Routes.splash,
      onGenerateRoute: Routes.generate,
    );
  }
}
