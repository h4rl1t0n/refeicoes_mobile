import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../models/receita/receita_response_dto.dart';
import '../../repository/organizacao/organizacao_repository.dart';

class SelecionarReceitaChat extends StatefulWidget {
  final String titulo;
  const SelecionarReceitaChat({super.key,this.titulo='Compartilhar receita'});
  @override
  State<SelecionarReceitaChat> createState() => _SelecionarReceitaChatState();
}

class _SelecionarReceitaChatState extends State<SelecionarReceitaChat> {
  List<ReceitaResponseDTO> receitas = [];
  bool carregando = true;
  String? erro;
  String busca = '';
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

  @override
  Widget build(BuildContext context) {
    final lista = receitas
        .where(
          (r) => (r.titulo ?? '').toLowerCase().contains(busca.toLowerCase()),
        )
        .toList();
    return AlertDialog(
      title: Text(widget.titulo),
      content: SizedBox(
        width: 440,
        height: MediaQuery.sizeOf(context).height * .5,
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => busca = v),
              decoration: const InputDecoration(
                labelText: 'Buscar receita',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: carregando
                  ? const Center(child: CircularProgressIndicator())
                  : erro != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(erro!),
                          TextButton(
                            onPressed: carregar,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    )
                  : lista.isEmpty
                  ? const Center(child: Text('Nenhuma receita encontrada.'))
                  : ListView.builder(
                      itemCount: lista.length,
                      itemBuilder: (context, i) => ListTile(
                        leading: const Icon(Icons.restaurant_menu),
                        title: Text(lista[i].titulo ?? 'Receita'),
                        onTap: lista[i].id == null
                            ? null
                            : () => Navigator.of(context).pop(lista[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
