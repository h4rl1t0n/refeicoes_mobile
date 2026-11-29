import 'package:flutter/material.dart';

import '../../../models/categoria/categoria_response_dto.dart';
import '../categoria_controller.dart';
import 'resumo_categoria.dart';

class RemoverCategoriaDialog extends StatelessWidget {
  final CategoriaResponseDTO categoria;
  final CategoriaController controller;
  const RemoverCategoriaDialog({
    super.key,
    required this.controller,
    required this.categoria,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      title: const Text('Remover categoria?'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ResumoCategoria(categoria: categoria),
            const SizedBox(height: 20),
            Text(
              'Deseja remover esta categoria? Esta ação não pode ser desfeita.',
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
            controller.removerCategoriaPorId(categoria: categoria);
          },
          icon: const Icon(Icons.delete, size: 18),
          label: const Text('Remover'),
        ),
      ],
    );
  }
}
