import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../app_module.dart';
import '../../../models/receita/receita_response_dto.dart';
import '../refeicoes_categoria_controller.dart';
import 'remover_refeicao_dialog.dart';
import 'adicionar_refeicao_categoria_dialog.dart';
import '../../../config/theme/components/resumo_receita.dart';

class OpcoesRefeicaoBootomSheet extends StatelessWidget {
  final RefeicoesCategoriaController controller;
  final ReceitaResponseDTO receita;
  const OpcoesRefeicaoBootomSheet({
    super.key,
    required this.receita,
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
            ResumoReceita(receita: receita),
            const SizedBox(height: 20),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.restaurant_menu, color: colors.primary),
                title: const Text('Ver receita'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  Navigator.of(context).pop();
                  await Modular.to.pushNamed(
                    routeReceitaRefeicao,
                    arguments: receita,
                  );
                  await controller.carregarReceitas();
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.edit, color: colors.primary),
                title: const Text('Editar receita'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final salvo = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => AdicionarRefeicaoCategoriaDialog(
                      controller: controller,
                      receita: receita,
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
                  'Remover refeição',
                  style: TextStyle(color: colors.error),
                ),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final remover = await showDialog<bool>(
                    context: context,
                    builder: (_) => RemoverRefeicaoDialog(
                      receita: receita,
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
