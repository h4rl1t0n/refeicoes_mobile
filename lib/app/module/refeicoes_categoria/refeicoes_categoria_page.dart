import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:mobx/mobx.dart';

import '../../core/loader.dart';
import '../../core/messages.dart';
import '../../core/page_status.dart';
import '../../models/categoria/categoria_response_dto.dart';
import 'components/adicionar_refeicao_categoria_dialog.dart';
import 'components/item_refeicoes.dart';
import 'refeicoes_categoria_controller.dart';

class RefeicoesCategoriaPage extends StatefulWidget {
  final CategoriaResponseDTO categoria;
  const RefeicoesCategoriaPage({super.key, required this.categoria});

  @override
  State<RefeicoesCategoriaPage> createState() => _RefeicoesCategoriaPageState();
}

class _RefeicoesCategoriaPageState extends State<RefeicoesCategoriaPage>
    with Loader, Messages {
  final controller = Modular.get<RefeicoesCategoriaController>();
  CategoriaResponseDTO get categoria => widget.categoria;
  List<ReactionDisposer> _disposers = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _setupReactions();
    });
    super.initState();
  }

  Future<void> _setupReactions() async {
    controller.idCategoria = categoria.id;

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
    ];
    await controller.carregarReceitas();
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

  void _adicionar() => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AdicionarRefeicaoCategoriaDialog(controller: controller),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(categoria.titulo ?? 'Refeições')),
      body: SafeArea(
        child: Observer(
          builder: (_) {
            final receitas = controller.listReceitas.toList();
            final erro = controller.status == PageStatus.error;
            return RefreshIndicator(
              onRefresh: controller.carregarReceitas,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('À mesa.', style: theme.textTheme.headlineLarge),
                          const SizedBox(height: 8),
                          Text(
                            categoria.descricao ??
                                'Escolha o próximo sabor do seu dia.',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${receitas.length} ${receitas.length == 1 ? 'refeição' : 'refeições'}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (receitas.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(32, 24, 32, 104),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              erro ? Icons.cloud_off : Icons.ramen_dining,
                              size: 56,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              erro
                                  ? 'Não foi possível carregar'
                                  : 'Um novo sabor começa aqui',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              erro
                                  ? 'Verifique sua conexão e tente novamente.'
                                  : 'Adicione a primeira refeição desta categoria.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            OutlinedButton.icon(
                              onPressed: erro
                                  ? controller.carregarReceitas
                                  : _adicionar,
                              icon: Icon(erro ? Icons.refresh : Icons.add),
                              label: Text(
                                erro
                                    ? 'Tentar novamente'
                                    : 'Adicionar refeição',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 104),
                      sliver: SliverList.separated(
                        itemCount: receitas.length,
                        separatorBuilder: (_, index) =>
                            const SizedBox(height: 20),
                        itemBuilder: (_, index) => Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: ItemRefeicoes(
                              receita: receitas[index],
                              controller: controller,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionar,
        icon: const Icon(Icons.add),
        label: const Text('Nova refeição'),
      ),
    );
  }
}
