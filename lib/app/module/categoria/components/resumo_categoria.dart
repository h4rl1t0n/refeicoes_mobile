import 'package:flutter/material.dart';

import '../../../models/categoria/categoria_response_dto.dart';
import 'imagem_categoria.dart';

class ResumoCategoria extends StatelessWidget {
  final CategoriaResponseDTO categoria;
  const ResumoCategoria({super.key, required this.categoria});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 64,
            height: 64,
            child: ImagemCategoria(url: categoria.imagemUrl),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                categoria.titulo ?? 'Categoria',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (categoria.descricao?.trim().isNotEmpty ?? false) ...[
                const SizedBox(height: 4),
                Text(
                  categoria.descricao!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
