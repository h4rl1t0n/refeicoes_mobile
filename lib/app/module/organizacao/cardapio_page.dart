import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app_module.dart';
import '../../models/cardapio/cardapio_item.dart';
import '../../models/receita/receita_response_dto.dart';
import '../../repository/organizacao/organizacao_repository.dart';
import '../chat/selecionar_receita_chat.dart';

class CardapioPage extends StatefulWidget {
  const CardapioPage({super.key});
  @override
  State<CardapioPage> createState() => _CardapioPageState();
}

class _CardapioPageState extends State<CardapioPage> {
  final repo = Modular.get<OrganizacaoRepository>();
  DateTime inicio = segundaCardapio(DateTime.now());
  int dia = DateTime.now().weekday - 1;
  List<CardapioItem> itens = [];
  bool carregando = true, ocupado = false;
  String? erro;
  static const tipos = {
    'CAFE': 'Café da manhã',
    'ALMOCO': 'Almoço',
    'LANCHE': 'Lanche',
    'JANTAR': 'Jantar',
  };
  static const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() {
      carregando = true;
      erro = null;
    });
    final semana = inicio;
    try {
      final lista = await repo.cardapio(semana);
      if (mounted && semana == inicio) setState(() => itens = lista);
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  void aviso(String texto) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texto)));
    }
  }

  Future<void> escolher(String tipo, CardapioItem? anterior) async {
    final receita = await showDialog<ReceitaResponseDTO>(
      context: context,
      builder: (_) => const SelecionarReceitaChat(titulo: 'Escolher receita'),
    );
    if (receita?.id == null || !mounted) return;
    String porcoes = '${anterior?.porcoes ?? receita!.porcoes}';
    final form = GlobalKey<FormState>();
    final quantidade = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quantas porções?'),
        content: Form(
          key: form,
          child: TextFormField(
            initialValue: porcoes,
            onChanged: (valor) => porcoes = valor,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Porções'),
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n == null || n < 1 || n > 10000
                  ? 'Informe de 1 a 10000 porções'
                  : null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) {
                Navigator.pop(context, int.parse(porcoes));
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (quantidade == null || !mounted) return;
    setState(() => ocupado = true);
    try {
      await repo.salvarCardapio(
        DateTime(inicio.year, inicio.month, inicio.day + dia),
        tipo,
        receita!.id!,
        quantidade,
      );
      await carregar();
    } catch (e) {
      aviso(e.toString());
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> remover(CardapioItem item) async {
    setState(() => ocupado = true);
    try {
      await repo.removerCardapio(item.id);
      await carregar();
    } catch (e) {
      aviso(e.toString());
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> gerar() async {
    final confirma = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gerar compras da semana?'),
        content: const Text(
          'Serão adicionados apenas os ingredientes das refeições ainda não enviadas à lista, ajustados pelas porções. Itens que já estão na lista serão mantidos. Alterar ou remover o cardápio não remove compras anteriores.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Adicionar ingredientes'),
          ),
        ],
      ),
    );
    if (confirma != true || !mounted) return;
    setState(() => ocupado = true);
    try {
      final total = await repo.comprasCardapio(inicio);
      await carregar();
      aviso(
        total == 0
            ? 'Todas as refeições desta semana já foram adicionadas.'
            : 'Ingredientes de $total refeições adicionados.',
      );
    } catch (e) {
      aviso(e.toString());
    } finally {
      if (mounted) setState(() => ocupado = false);
    }
  }

  Future<void> abrir(CardapioItem item) async {
    try {
      final receita = await repo.receita(item.receitaId!);
      if (mounted) {
        await Modular.to.pushNamed(routeReceitaRefeicao, arguments: receita);
      }
    } catch (e) {
      aviso(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final selecionado = DateTime(inicio.year, inicio.month, inicio.day + dia);
    final fim = DateTime(inicio.year, inicio.month, inicio.day + 6);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cardápio semanal'),
        actions: [
          IconButton(
            tooltip: 'Lista de compras',
            onPressed: () => Modular.to.pushNamed(routeListaCompras),
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Semana anterior',
                  onPressed: ocupado || carregando
                      ? null
                      : () {
                          setState(
                            () => inicio = DateTime(
                              inicio.year,
                              inicio.month,
                              inicio.day - 7,
                            ),
                          );
                          carregar();
                        },
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    '${inicio.day}/${inicio.month} a ${fim.day}/${fim.month}/${fim.year}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Próxima semana',
                  onPressed: ocupado || carregando
                      ? null
                      : () {
                          setState(
                            () => inicio = DateTime(
                              inicio.year,
                              inicio.month,
                              inicio.day + 7,
                            ),
                          );
                          carregar();
                        },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: List.generate(
                7,
                (i) => ChoiceChip(
                  label: Text(
                    '${dias[i]} ${DateTime(inicio.year, inicio.month, inicio.day + i).day}',
                  ),
                  selected: dia == i,
                  onSelected: ocupado ? null : (_) => setState(() => dia = i),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (carregando) const LinearProgressIndicator(),
            if (erro != null)
              Card(
                child: ListTile(
                  title: Text(erro!),
                  trailing: TextButton(
                    onPressed: carregar,
                    child: const Text('Tentar novamente'),
                  ),
                ),
              ),
            if (!carregando && erro == null)
              for (final tipo in tipos.entries)
                Builder(
                  builder: (context) {
                    final encontrados = itens.where(
                      (i) =>
                          dataCardapio(i.dia) == dataCardapio(selecionado) &&
                          i.refeicao == tipo.key,
                    );
                    final item = encontrados.firstOrNull;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              tipo.value,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (item == null)
                              TextButton.icon(
                                onPressed: ocupado
                                    ? null
                                    : () => escolher(tipo.key, null),
                                icon: const Icon(Icons.add),
                                label: const Text('Escolher receita'),
                              )
                            else ...[
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(item.titulo),
                                subtitle: Text(
                                  '${item.porcoes} porções${item.comprasGeradas ? ' · Compras adicionadas' : ''}${!item.disponivel ? ' · Receita removida' : ''}',
                                ),
                                onTap: item.disponivel
                                    ? () => abrir(item)
                                    : null,
                              ),
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: ocupado
                                        ? null
                                        : () => escolher(tipo.key, item),
                                    icon: const Icon(Icons.edit),
                                    label: const Text('Alterar'),
                                  ),
                                  TextButton.icon(
                                    onPressed: ocupado
                                        ? null
                                        : () => remover(item),
                                    icon: const Icon(Icons.delete),
                                    label: const Text('Remover'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: ocupado || carregando || erro != null || itens.isEmpty
                  ? null
                  : gerar,
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(ocupado ? 'Aguarde...' : 'Gerar compras da semana'),
            ),
          ],
        ),
      ),
    );
  }
}
