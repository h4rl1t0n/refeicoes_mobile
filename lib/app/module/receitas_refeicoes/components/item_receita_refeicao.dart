import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../models/receita/item_receita.dart';
import '../receitas_refeicoes_controller.dart';
import 'adicionar_item_dialog.dart';
import 'remover_item_dialog.dart';

class ItemReceitaRefeicao extends StatelessWidget {
  final ReceitasRefeicoesController controller;
  final List<ItemReceita> itens;
  final String titulo;
  final double fatorPorcoes;
  const ItemReceitaRefeicao({
    super.key,
    required this.itens,
    required this.titulo,
    required this.controller,
    this.fatorPorcoes = 1,
  });
  bool get ingredientes => titulo == 'Ingredientes';

  Future<void> abrirFormulario(
    BuildContext context, [
    ItemReceita? item,
  ]) async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdicionarItemDialog(
        ingrediente: ingredientes,
        item: item,
        onSalvar: (dados) => controller.salvarItem(
          ingrediente: ingredientes,
          dados: dados,
          id: item?.id,
        ),
      ),
    );
  }

  void mensagem(BuildContext context, String? erro) {
    if (context.mounted && erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  Future<void> remover(BuildContext context, ItemReceita item) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => RemoverItemDialog(item: item.descricao(), titulo: titulo),
    );
    if (confirmado != true || !context.mounted) return;
    final erro = await controller.removerItem(
      ingrediente: ingredientes,
      id: item.id,
    );
    mensagem(context, erro);
  }

  Widget linha(BuildContext context, int index, bool bloqueado) {
    final item = itens[index];
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      key: ValueKey('$titulo-${item.id}'),
      onTap: bloqueado ? null : () => abrirFormulario(context, item),
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: ingredientes
            ? const Icon(Icons.kitchen, size: 20)
            : Text('${index + 1}'),
      ),
      title: Text(
        ingredientes ? item.descricao(fator: fatorPorcoes) : item.item,
      ),
      subtitle: const Text('Toque para editar'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Remover item',
            onPressed: bloqueado ? null : () => remover(context, item),
            icon: const Icon(Icons.delete, size: 20),
          ),
          if (!ingredientes)
            ReorderableDragStartListener(
              index: index,
              enabled: !bloqueado,
              child: const Tooltip(
                message: 'Arraste para reordenar',
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (_) {
      final bloqueado = controller.salvando;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                ingredientes ? Icons.kitchen : Icons.format_list_numbered,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ingredientes ? titulo : 'Modo de preparo',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                onPressed: bloqueado ? null : () => abrirFormulario(context),
                tooltip: ingredientes
                    ? 'Adicionar ingrediente'
                    : 'Adicionar passo',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          if (!ingredientes && itens.length > 1)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Arraste pela alça para mudar a sequência.'),
            ),
          const SizedBox(height: 12),
          if (itens.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  ingredientes
                      ? 'Adicione os ingredientes no botão +.'
                      : 'Adicione o primeiro passo no botão +.',
                ),
              ),
            )
          else
            Card(
              child: ingredientes
                  ? Column(
                      children: List.generate(
                        itens.length,
                        (index) => linha(context, index, bloqueado),
                      ),
                    )
                  : ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      buildDefaultDragHandles: false,
                      itemCount: itens.length,
                      itemBuilder: (context, index) =>
                          linha(context, index, bloqueado),
                      onReorderItem: (origem, destino) async {
                        final erro = await controller.reordenarPassos(
                          origem,
                          destino,
                        );
                        mensagem(context, erro);
                      },
                    ),
            ),
        ],
      );
    },
  );
}
