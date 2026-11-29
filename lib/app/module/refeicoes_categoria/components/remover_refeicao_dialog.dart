import 'package:flutter/material.dart';

import '../../../models/receita/receita_response_dto.dart';
import '../refeicoes_categoria_controller.dart';
import '../../../config/theme/components/resumo_receita.dart';

class RemoverRefeicaoDialog extends StatelessWidget {
  final ReceitaResponseDTO receita;
  final RefeicoesCategoriaController controller;
  const RemoverRefeicaoDialog({
    super.key,
    required this.controller,
    required this.receita,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      title: const Text('Remover refeição?'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResumoReceita(receita: receita),
            const SizedBox(height: 20),
            Text(
              'Deseja remover esta refeição? Esta ação não pode ser desfeita.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () {
            Navigator.of(context).pop(true);
            controller.idRefeicao = receita.id;
            controller.removerRefeicao();
          },
          icon: const Icon(Icons.delete, size: 18),
          label: const Text('Remover'),
        ),
      ],
    );
  }
}
