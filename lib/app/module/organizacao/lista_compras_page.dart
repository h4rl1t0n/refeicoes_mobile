import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../models/compras/compra_item.dart';
import '../../repository/organizacao/organizacao_repository.dart';
import '../receitas_refeicoes/components/adicionar_item_dialog.dart';
import 'selecionar_receitas_dialog.dart';

class ListaComprasPage extends StatefulWidget {
  const ListaComprasPage({super.key});
  @override
  State<ListaComprasPage> createState() => _ListaComprasPageState();
}

class _ListaComprasPageState extends State<ListaComprasPage> {
  final repo = Modular.get<OrganizacaoRepository>();
  List<CompraItem> itens = [];
  bool carregando = true;
  bool salvando = false;
  String? erro;
  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    if (salvando) return;
    setState(() {
      carregando = true;
      erro = null;
    });
    try {
      final dados = await repo.compras();
      if (mounted) setState(() => itens = dados);
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> executar(Future<void> Function() operacao) async {
    if (salvando || carregando) return;
    setState(() => salvando = true);
    try {
      await operacao();
      final dados = await repo.compras();
      if (mounted) {
        setState(() {
          itens = dados;
          erro = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  Future<void> adicionarReceitas() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => SelecionarReceitasDialog(
        onAdicionar: (selecoes) async {
          try {
            final dados = await repo.adicionarReceitas(selecoes);
            if (mounted) {
              setState(() {
                itens = dados;
                erro = null;
              });
            }
            return null;
          } catch (e) {
            return e.toString();
          }
        },
      ),
    );
  }

  Future<void> adicionarManual() async {
    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdicionarItemDialog(
        ingrediente: true,
        onSalvar: (item) async {
          try {
            final dados = await repo.adicionarItem(item);
            if (mounted) {
              setState(() {
                itens = dados;
                erro = null;
              });
            }
            return null;
          } catch (e) {
            return e.toString();
          }
        },
      ),
    );
  }

  Future<void> limpar() async {
    final sim = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover itens comprados?'),
        content: const Text('Os itens pendentes serão mantidos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (sim == true && mounted) await executar(repo.limparComprados);
  }

  @override
  Widget build(BuildContext context) {
    final comprados = itens.where((item) => item.comprado).length;
    final bloqueado = carregando || salvando;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de compras'),
        actions: [
          IconButton(
            tooltip: 'Adicionar item',
            onPressed: bloqueado ? null : adicionarManual,
            icon: const Icon(Icons.add),
          ),
          IconButton(
            tooltip: 'Limpar comprados',
            onPressed: bloqueado || comprados == 0 ? null : limpar,
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: carregar,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              Text(
                'Tudo para a próxima receita.',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text('$comprados de ${itens.length} itens comprados'),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: itens.isEmpty ? 0 : comprados / itens.length,
              ),
              if (salvando)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: LinearProgressIndicator(),
                ),
              const SizedBox(height: 24),
              if (carregando)
                const Center(child: CircularProgressIndicator())
              else if (erro != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(erro!),
                        TextButton(
                          onPressed: carregar,
                          child: const Text('Tentar novamente'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (itens.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(Icons.shopping_cart, size: 44),
                        SizedBox(height: 16),
                        Text(
                          'Sua lista está vazia. Selecione receitas para reunir os ingredientes ou adicione um item pelo botão +.',
                        ),
                      ],
                    ),
                  ),
                ),
              if (!carregando && erro == null)
                for (final item in itens)
                  Card(
                    key: ValueKey(item.id),
                    child: CheckboxListTile(
                      value: item.comprado,
                      onChanged: bloqueado
                          ? null
                          : (value) => executar(
                              () => repo.marcar(item.id, value == true),
                            ),
                      title: Text(
                        item.descricao,
                        style: TextStyle(
                          decoration: item.comprado
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      secondary: IconButton(
                        tooltip: 'Remover item',
                        onPressed: bloqueado
                            ? null
                            : () => executar(() => repo.remover(item.id)),
                        icon: const Icon(Icons.delete),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: bloqueado ? null : adicionarReceitas,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Adicionar receitas'),
      ),
    );
  }
}
