import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mobx/mobx.dart';

import '../../app_module.dart';
import '../../core/loader.dart';
import '../../config/theme/components/botao_chat.dart';
import '../../core/messages.dart';
import '../../core/page_status.dart';
import 'categoria_controller.dart';
import 'components/adicionar_categoria_dialog.dart';
import 'components/item_categoria.dart';

class CategoriaPage extends StatefulWidget {
  const CategoriaPage({super.key});

  @override
  State<CategoriaPage> createState() => _CategoriaPageState();
}

class _CategoriaPageState extends State<CategoriaPage> with Loader, Messages {
  final controller = Modular.get<CategoriaController>();
  List<ReactionDisposer> _disposers = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _setupReactions();
    });
    super.initState();
  }

  Future<void> _setupReactions() async {
    _disposers = [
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
            showSuccess(controller.successMessage ?? '', fixed: true);
            break;
          case PageStatus.error:
            hideLoader();
            showError(controller.errorMessage ?? '', fixed: true);
            break;
        }
      }),
      when((_) => controller.listCategorias.isEmpty, () async {
        await controller.loadingListCategorias();
      }),
    ];
  }

  @override
  void dispose() {
    _disposeReactions();
    super.dispose();
  }

  void _disposeReactions() {
    for (var dispose in _disposers) {
      dispose();
    }
  }

  void _adicionarCategoria() {
    showDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (_) => AdicionarCategoriaDialog(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu receituário'),
        actions: [
          const BotaoChat(),
          PopupMenuButton<String>(
            tooltip:'Organizar e cozinhar',icon:const Icon(Icons.restaurant),
            onSelected:(rota)=>Modular.to.pushNamed(rota),
            itemBuilder:(_)=>const [PopupMenuItem(value:'/cardapio/',child:Text('Cardápio semanal')),PopupMenuItem(value:'/temporizadores/',child:Text('Temporizadores'))],
          ),
          IconButton(
            tooltip: 'Minha conta',
            onPressed: () => Modular.to.pushNamed('/conta/'),
            icon: const Icon(Icons.account_circle),
          ),
          IconButton(
            tooltip: 'Favoritos',
            onPressed: () => Modular.to.pushNamed(routeFavoritos),
            icon: const Icon(Icons.favorite),
          ),
          IconButton(
            tooltip: 'Lista de compras',
            onPressed: () => Modular.to.pushNamed(routeListaCompras),
            icon: const Icon(Icons.shopping_cart),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton.filledTonal(
              tooltip: 'Nova categoria',
              onPressed: _adicionarCategoria,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Observer(
          builder: (_) {
            final categorias = controller.listCategorias.toList();
            final erro = controller.status == PageStatus.error;
            return RefreshIndicator(
              onRefresh: controller.loadingListCategorias,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Receitas para\ncada momento.',
                            style: theme.textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Seus sabores favoritos, do seu jeito.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          if (categorias.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              '${categorias.length} ${categorias.length == 1 ? 'categoria' : 'categorias'}',
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (categorias.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 100),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                erro ? Icons.cloud_off : Icons.restaurant_menu,
                                size: 40,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              erro
                                  ? 'Não foi possível carregar'
                                  : 'Suas receitas começam aqui',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              erro
                                  ? 'Verifique sua conexão e tente novamente.'
                                  : 'Crie sua primeira categoria para organizar as refeições do seu jeito.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 24),
                            OutlinedButton.icon(
                              onPressed: erro
                                  ? controller.loadingListCategorias
                                  : _adicionarCategoria,
                              icon: Icon(erro ? Icons.refresh : Icons.add),
                              label: Text(
                                erro ? 'Tentar novamente' : 'Criar categoria',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 104),
                      sliver: SliverLayoutBuilder(
                        builder: (context, constraints) {
                          final columns = (constraints.crossAxisExtent / 165)
                              .floor()
                              .clamp(1, 5);
                          final textScale =
                              MediaQuery.textScalerOf(context).scale(14) / 14;
                          return SliverGrid.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisExtent:
                                      280 + (textScale - 1).clamp(0, 3) * 120,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                ),
                            itemCount: categorias.length,
                            itemBuilder: (_, index) => ItemCategoria(
                              key: ValueKey(categorias[index].id),
                              categoria: categorias[index],
                              controller: controller,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
