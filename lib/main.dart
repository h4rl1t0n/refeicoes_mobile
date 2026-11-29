import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'app/app_module.dart';
import 'app/core/notificacoes_service.dart';
import 'app/app_widget.dart';
import 'app/config/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.instance.carregar();
  await NotificacoesService.instance.inicializar();
  runApp(ModularApp(module: AppModule(), child: AppWidget()));
}
