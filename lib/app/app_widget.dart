import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'config/theme/theme.dart' as app_theme;
import 'config/theme/theme_controller.dart';

class AppWidget extends StatelessWidget {
  const AppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController.instance,
      builder: (context, _) => MaterialApp.router(
        title: 'Receitas',
        theme: app_theme.Theme.claro(ThemeController.instance.paleta),
        darkTheme: app_theme.Theme.escuro(ThemeController.instance.paleta),
        themeMode: ThemeController.instance.mode,
        debugShowCheckedModeBanner: false,
        routerConfig: Modular.routerConfig,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('pt', 'BR')],
      ),
    );
  }
}
