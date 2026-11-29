import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mobx/mobx.dart';

import '../../config/theme/components/imagem_remota.dart';
import '../../config/theme/components/resumo_receita.dart';
import '../../core/loader.dart';
import '../../app_module.dart';
import '../../config/theme/components/botao_favorito.dart';
import '../../models/compras/compra_item.dart';
import '../../repository/organizacao/organizacao_repository.dart';
import '../../core/messages.dart';
import '../../core/page_status.dart';
import '../../models/receita/receita_response_dto.dart';
import 'components/item_receita_refeicao.dart';
import 'receitas_refeicoes_controller.dart';

class ReceitasRefeicoesPage extends StatefulWidget {
  final ReceitaResponseDTO receita;

  const ReceitasRefeicoesPage({super.key, required this.receita});

  @override
  State<ReceitasRefeicoesPage> createState() => _ReceitasRefeicoesPageState();
}

class _ReceitasRefeicoesPageState extends State<ReceitasRefeicoesPage>
    with Loader, Messages {
  final controller = Modular.get<ReceitasRefeicoesController>();
  ReceitaResponseDTO get receita => widget.receita;
  final List<ReactionDisposer> _disposers = [];
  late int porcoesSelecionadas;
  bool adicionandoCompras = false;

  @override
  void initState() {
    super.initState();
    controller.idRefeicao = receita.id;
    porcoesSelecionadas = receita.porcoes > 0 ? receita.porcoes : 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _setupReactions();
        controller.carregarTodosOsDados();
      }
    });
  }

  void _setupReactions() {
    _disposers.addAll([
      reaction((_) => controller.status, (status) {
        switch (status) {
          case PageStatus.initial:
            break;
          case PageStatus.loading:
            showLoader();
            break;
          case PageStatus.loaded:
            hideLoader();
            break;
          case PageStatus.success:
            hideLoader();
            showSuccess(controller.successMessage ?? 'Sucesso!', fixed: true);
            break;
          case PageStatus.error:
            hideLoader();
            showError(controller.errorMessage ?? 'Erro!', fixed: true);
            break;
        }
      }),
    ]);
  }

  @override
  void dispose() {
    for (var dispose in _disposers) {
      dispose();
    }
    super.dispose();
  }

  Future<void> adicionarCompras() async {
    if (adicionandoCompras || receita.id == null) return;
    setState(() => adicionandoCompras = true);
    try {
      await Modular.get<OrganizacaoRepository>().adicionarReceitas([
        ReceitaCompra(receitaId: receita.id!, porcoes: porcoesSelecionadas),
      ]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ingredientes adicionados à lista de compras.'),
            action: SnackBarAction(
              label: 'Ver lista',
              onPressed: () => Modular.to.pushNamed(routeListaCompras),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => adicionandoCompras = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(receita.titulo ?? 'Receita'),
        actions: [
          IconButton(
            tooltip: 'Enviar receita em uma conversa',
            onPressed: () =>
                Modular.to.pushNamed('/conversas/', arguments: receita),
            icon: const Icon(Icons.share),
          ),
          BotaoFavorito(receita: receita),
          IconButton(
            tooltip: 'Lista de compras',
            onPressed: () => Modular.to.pushNamed(routeListaCompras),
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.carregarTodosOsDados,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: SizedBox(
                          height: 260,
                          child: ImagemRemota(url: receita.imagemUrl),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        receita.titulo ?? 'Sua receita',
                        style: theme.textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 16),
                      InformacoesReceita(receita: receita),
                      const SizedBox(height:16),
                      FilledButton.icon(onPressed:receita.id==null?null:()=>Modular.to.pushNamed('/preparo/',arguments:receita),icon:const Icon(Icons.play_circle),label:const Text('Iniciar preparo guiado')),
                      if (receita.descricao?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 20),
                        Text(
                          receita.descricao!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.people),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Porções: $porcoesSelecionadas',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Diminuir porções',
                                    onPressed: porcoesSelecionadas > 1
                                        ? () => setState(
                                            () => porcoesSelecionadas--,
                                          )
                                        : null,
                                    icon: const Icon(Icons.remove),
                                  ),
                                  IconButton(
                                    tooltip: 'Aumentar porções',
                                    onPressed: porcoesSelecionadas < 999
                                        ? () => setState(
                                            () => porcoesSelecionadas++,
                                          )
                                        : null,
                                    icon: const Icon(Icons.add),
                                  ),
                                ],
                              ),
                              Text(
                                'Receita original: ${receita.porcoes} porções. As quantidades abaixo são ajustadas apenas para consulta.',
                                style: theme.textTheme.bodySmall,
                              ),
                              if (porcoesSelecionadas != receita.porcoes)
                                TextButton(
                                  onPressed: () => setState(
                                    () => porcoesSelecionadas =
                                        receita.porcoes > 0
                                        ? receita.porcoes
                                        : 1,
                                  ),
                                  child: const Text(
                                    'Voltar ao rendimento original',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Observer(
                        builder: (_) => FilledButton.icon(
                          onPressed:
                              adicionandoCompras ||
                                  controller.listIngredientes.isEmpty
                              ? null
                              : adicionarCompras,
                          icon: const Icon(Icons.add_shopping_cart),
                          label: Text(
                            adicionandoCompras
                                ? 'Adicionando...'
                                : 'Adicionar ingredientes às compras',
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Observer(
                        builder: (_) => Column(
                          children: [
                            if (controller.status == PageStatus.error)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: OutlinedButton.icon(
                                  onPressed: controller.carregarTodosOsDados,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text(
                                    'Tentar carregar novamente',
                                  ),
                                ),
                              ),
                            ItemReceitaRefeicao(
                              titulo: 'Ingredientes',
                              fatorPorcoes:
                                  porcoesSelecionadas /
                                  (receita.porcoes > 0 ? receita.porcoes : 1),
                              controller: controller,
                              itens: controller.listIngredientes.toList(),
                            ),
                            const SizedBox(height: 24),
                            ItemReceitaRefeicao(
                              titulo: 'Passos',
                              controller: controller,
                              itens: controller.listPassos.toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
