import 'package:flutter/material.dart';

import '../theme_controller.dart';

class BotaoTema extends StatelessWidget {
  const BotaoTema({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => PopupMenuButton<ThemeMode>(
        tooltip: 'Tema do app: ${controller.descricao}',
        enabled: !controller.salvando,
        initialValue: controller.mode,
        icon: Icon(switch (controller.mode) {
          ThemeMode.light => Icons.light_mode,
          ThemeMode.dark => Icons.dark_mode,
          ThemeMode.system => Icons.brightness_auto,
        }),
        onSelected: (valor) async {
          try {
            await controller.definir(valor);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Não foi possível salvar o tema. Tente novamente.',
                  ),
                ),
              );
            }
          }
        },
        itemBuilder: (_) => [
          for (final tema in ThemeMode.values)
            PopupMenuItem(
              value: tema,
              child: Row(
                children: [
                  Icon(switch (tema) {
                    ThemeMode.light => Icons.light_mode,
                    ThemeMode.dark => Icons.dark_mode,
                    ThemeMode.system => Icons.brightness_auto,
                  }, size: 20),
                  const SizedBox(width: 12),
                  Text(switch (tema) {
                    ThemeMode.light => 'Claro',
                    ThemeMode.dark => 'Escuro',
                    ThemeMode.system => 'Usar tema do sistema',
                  }),
                  if (controller.mode == tema) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.check, size: 18),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
