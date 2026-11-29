import 'package:flutter/material.dart';

class RemoverItemDialog extends StatelessWidget {
  final String titulo;
  final String item;
  const RemoverItemDialog({
    super.key,
    required this.item,
    required this.titulo,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(
        titulo == 'Ingredientes' ? 'Remover ingrediente?' : 'Remover passo?',
      ),
      scrollable: true,
      content: SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 16),
            const Text('Este item será removido da receita.'),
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
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.delete),
          label: const Text('Remover'),
        ),
      ],
    );
  }
}
