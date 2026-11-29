import 'package:flutter/material.dart';

import '../../../models/receita/receita_response_dto.dart';
import 'imagem_remota.dart';

class ResumoReceita extends StatelessWidget {
  final ReceitaResponseDTO receita;
  const ResumoReceita({super.key, required this.receita});
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: 64,
          height: 64,
          child: ImagemRemota(url: receita.imagemUrl),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              receita.titulo ?? 'Refeição',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              receita.descricao ?? '',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    ],
  );
}

class InformacoesReceita extends StatelessWidget {
  final ReceitaResponseDTO receita;
  const InformacoesReceita({super.key, required this.receita});
  @override
  Widget build(BuildContext context) {
    final dificuldade = switch (receita.dificuldade?.toUpperCase()) {
      'FACIL' => 'Fácil',
      'MEDIO' => 'Médio',
      'DIFICIL' => 'Difícil',
      _ => receita.dificuldade ?? 'Não informada',
    };
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _info(
          context,
          Icons.schedule,
          receita.tempoPreparo == null
              ? 'Tempo não informado'
              : '${receita.tempoPreparo} min',
        ),
        _info(context, Icons.restaurant, dificuldade),
      ],
    );
  }

  Widget _info(BuildContext context, IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 6,
    children: [
      Icon(icon, size: 17, color: Theme.of(context).colorScheme.primary),
      Text(text, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}
