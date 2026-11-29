import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../models/receita/receita_response_dto.dart';
import '../../models/compras/compra_item.dart';
import '../../repository/organizacao/organizacao_repository.dart';

class SelecionarReceitasDialog extends StatefulWidget {
  final Future<String?> Function(List<ReceitaCompra>) onAdicionar;
  const SelecionarReceitasDialog({super.key, required this.onAdicionar});
  @override
  State<SelecionarReceitasDialog> createState() =>
      _SelecionarReceitasDialogState();
}

class _SelecionarReceitasDialogState extends State<SelecionarReceitasDialog> {
  List<ReceitaResponseDTO> receitas = [];
  final selecionadas = <int, int>{};
  bool carregando = true;
  bool salvando = false;
  String? erro;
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
    try {
      final dados = await Modular.get<OrganizacaoRepository>().receitas();
      if (mounted) setState(() => receitas = dados);
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> adicionar() async {
    if (salvando || selecionadas.isEmpty) return;
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      final mensagem = await widget.onAdicionar(
        selecionadas.entries
            .map((e) => ReceitaCompra(receitaId: e.key, porcoes: e.value))
            .toList(),
      );
      if (!mounted) return;
      setState(() {
        salvando = false;
        erro = mensagem;
      });
      if (mensagem == null) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          salvando = false;
          erro = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !salvando,
    child: AlertDialog(
      title: const Text('Adicionar receitas'),
      content: SizedBox(
        width: 500,
        height: MediaQuery.sizeOf(context).height * .55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Selecione as receitas e as porções desejadas. Ingredientes iguais com a mesma unidade serão somados.',
            ),
            const SizedBox(height: 16),
            if (erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  erro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Expanded(
              child: carregando
                  ? const Center(child: CircularProgressIndicator())
                  : receitas.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            erro == null
                                ? 'Cadastre receitas com ingredientes para começar.'
                                : 'Não foi possível carregar as receitas.',
                          ),
                          TextButton(
                            onPressed: carregar,
                            child: const Text('Atualizar'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: receitas.length,
                      itemBuilder: (context, index) {
                        final receita = receitas[index];
                        final id = receita.id;
                        final selecionada = selecionadas.containsKey(id);
                        final podeSelecionar =
                            !salvando &&
                            id != null &&
                            (receita.ingredientes?.isNotEmpty ?? false);
                        return Card(
                          child: Column(
                            children: [
                              CheckboxListTile(
                                value: selecionada,
                                title: Text(receita.titulo ?? 'Receita'),
                                subtitle: Text(
                                  (receita.ingredientes?.isEmpty ?? true)
                                      ? 'Esta receita ainda não tem ingredientes.'
                                      : '${receita.ingredientes!.length} ingredientes · ${receita.porcoes} porções',
                                ),
                                onChanged: !podeSelecionar
                                    ? null
                                    : (value) => setState(() {
                                        if (value == true) {
                                          selecionadas[id] = receita.porcoes
                                              .clamp(1, 10000);
                                        } else {
                                          selecionadas.remove(id);
                                        }
                                      }),
                              ),
                              if (selecionada)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    0,
                                    16,
                                    8,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Preparar ${selecionadas[id]} porções',
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'Diminuir porções',
                                        onPressed:
                                            salvando || selecionadas[id]! <= 1
                                            ? null
                                            : () => setState(
                                                () => selecionadas[id!] =
                                                    selecionadas[id]! - 1,
                                              ),
                                        icon: const Icon(Icons.remove),
                                      ),
                                      IconButton(
                                        tooltip: 'Aumentar porções',
                                        onPressed:
                                            salvando ||
                                                selecionadas[id]! >= 10000
                                            ? null
                                            : () => setState(
                                                () => selecionadas[id!] =
                                                    selecionadas[id]! + 1,
                                              ),
                                        icon: const Icon(Icons.add),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: salvando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: salvando || carregando || selecionadas.isEmpty
              ? null
              : adicionar,
          icon: salvando
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_shopping_cart),
          label: Text(
            salvando ? 'Adicionando...' : 'Adicionar (${selecionadas.length})',
          ),
        ),
      ],
    ),
  );
}
