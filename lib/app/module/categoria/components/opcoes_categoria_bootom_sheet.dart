import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../app_module.dart';
import '../../../models/categoria/categoria_response_dto.dart';
import '../categoria_controller.dart';
import 'remover_categoria_dialog.dart';
import 'resumo_categoria.dart';
import 'editar_categoria_dialog.dart';

class OpcoesCategoriaBootomSheet extends StatelessWidget {
  final CategoriaController controller;
  final CategoriaResponseDTO categoria;
  const OpcoesCategoriaBootomSheet({
    super.key,
    required this.categoria,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResumoCategoria(categoria: categoria),
            const SizedBox(height: 20),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.restaurant_menu, color: colors.primary),
                title: const Text('Ver refeições'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  Navigator.of(context).pop();
                  await Modular.to.pushNamed(
                    routeRefeicaoCategoria,
                    arguments: categoria,
                  );
                  await controller.loadingListCategorias();
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                enabled: true,
                leading: Icon(Icons.edit, color: colors.primary),
                title: const Text('Editar categoria'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final salvo = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => EditarCategoriaDialog(
                      categoria: categoria,
                      controller: controller,
                    ),
                  );
                  if (salvo == true && context.mounted) navigator.pop();
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.delete, color: colors.error),
                title: Text(
                  'Remover categoria',
                  style: TextStyle(color: colors.error),
                ),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final remover = await showDialog<bool>(
                    context: context,
                    builder: (_) => RemoverCategoriaDialog(
                      categoria: categoria,
                      controller: controller,
                    ),
                  );
                  if (remover == true && context.mounted) navigator.pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
