import 'package:flutter/material.dart';

import '../../config/theme/app_paleta.dart';
import '../../config/theme/theme_controller.dart';

class AparenciaPage extends StatelessWidget {
  const AparenciaPage({super.key});
  Future<void> mudar(
    BuildContext context,
    Future<void> Function() salvar,
  ) async {
    try {
      await salvar();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar a aparência. Tente novamente.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Aparência')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Do seu jeito.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Escolha o modo de exibição e uma paleta. As cores se adaptam aos temas claro e escuro.',
              ),
              const SizedBox(height: 28),
              Text(
                'Modo de exibição',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final modo in ThemeMode.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      selected: controller.mode == modo,
                      selectedTileColor: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      leading: Icon(switch (modo) {
                        ThemeMode.system => Icons.brightness_auto,
                        ThemeMode.light => Icons.light_mode,
                        ThemeMode.dark => Icons.dark_mode,
                      }),
                      title: Text(switch (modo) {
                        ThemeMode.system => 'Usar tema do sistema',
                        ThemeMode.light => 'Claro',
                        ThemeMode.dark => 'Escuro',
                      }),
                      trailing: controller.mode == modo
                          ? const Icon(Icons.check)
                          : null,
                      onTap: controller.salvando
                          ? null
                          : () =>
                                mudar(context, () => controller.definir(modo)),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                'Paleta de cores',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (final paleta in AppPaleta.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: paleta.cor,
                        child: controller.paleta == paleta
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                      title: Text(paleta.nome),
                      subtitle: Text(
                        controller.paleta == paleta
                            ? 'Paleta selecionada'
                            : 'Toque para experimentar',
                      ),
                      trailing: controller.paleta == paleta
                          ? Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onTap: controller.salvando
                          ? null
                          : () => mudar(
                              context,
                              () => controller.definirPaleta(paleta),
                            ),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              const Text('Sua preferência fica salva neste aparelho.'),
            ],
          ),
        ),
      ),
    );
  }
}
