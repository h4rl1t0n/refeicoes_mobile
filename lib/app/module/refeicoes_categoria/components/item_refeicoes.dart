import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../app_module.dart';
import '../../../config/theme/components/botao_favorito.dart';
import '../../../config/theme/components/imagem_remota.dart';
import '../../../config/theme/components/resumo_receita.dart';
import '../../../models/receita/receita_response_dto.dart';
import '../refeicoes_categoria_controller.dart';
import 'opcoes_refeicao_bootom_sheet.dart';

class ItemRefeicoes extends StatefulWidget {
  final RefeicoesCategoriaController controller;
  final ReceitaResponseDTO receita;

  const ItemRefeicoes({
    super.key,
    required this.receita,
    required this.controller,
  });

  @override
  State<ItemRefeicoes> createState() => _ItemRefeicoesState();
}

class _ItemRefeicoesState extends State<ItemRefeicoes> {
  RefeicoesCategoriaController get controller => widget.controller;
  ReceitaResponseDTO get receita => widget.receita;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 210,
                width: double.infinity,
                child: ImagemRemota(url: receita.imagemUrl),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: abrirTelaReceitaRefeicao,
                    onLongPress: abrirOpcoesRefeicaoBootomSheet,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: BotaoFavorito(receita: receita),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton.filledTonal(
                  tooltip: 'Opções da refeição',
                  onPressed: abrirOpcoesRefeicaoBootomSheet,
                  icon: const Icon(Icons.more_horiz),
                ),
              ),
            ],
          ),
          InkWell(
            onTap: abrirTelaReceitaRefeicao,
            onLongPress: abrirOpcoesRefeicaoBootomSheet,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    receita.titulo ?? 'Refeição',
                    style: theme.textTheme.titleLarge,
                  ),
                  if (receita.descricao?.trim().isNotEmpty ?? false) ...[
                    const SizedBox(height: 8),
                    Text(
                      receita.descricao!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  InformacoesReceita(receita: receita),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> abrirTelaReceitaRefeicao() async {
    await Modular.to.pushNamed(routeReceitaRefeicao, arguments: receita);
    if (mounted) await controller.carregarReceitas();
  }

  void abrirOpcoesRefeicaoBootomSheet() async {
    return showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (context) {
        return OpcoesRefeicaoBootomSheet(
          receita: receita,
          controller: controller,
        );
      },
    );
  }
}
