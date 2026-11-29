import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/cozinha_timers.dart';
import '../../core/sessao_service.dart';
import '../../models/receita/receita_response_dto.dart';
import '../../models/receita/item_receita.dart';
import '../../repository/organizacao/organizacao_repository.dart';
import 'temporizadores_page.dart';

class PreparoGuiadoPage extends StatefulWidget {
  final ReceitaResponseDTO receita;
  const PreparoGuiadoPage({super.key, required this.receita});
  @override
  State<PreparoGuiadoPage> createState() => _PreparoGuiadoPageState();
}

class _PreparoGuiadoPageState extends State<PreparoGuiadoPage>
    with WidgetsBindingObserver {
  static const tela = MethodChannel('refeicoes/cozinha');
  final sessao = Modular.get<SessaoService>();
  late final String chave;
  List<ItemReceita> passos = [];
  Set<String> concluidos = {};
  int atual = 0;
  bool carregando = true, ativo = true, naFrente = true;
  String? erro;
  Future<void> _gravacao = Future.value();
  @override
  void initState() {
    super.initState();
    chave = 'preparo_${sessao.usuario?['id']}_${widget.receita.id}';
    WidgetsBinding.instance.addObserver(this);
    CozinhaTimers.instance.vincular(sessao);
    carregar();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    naFrente = ModalRoute.of(context)?.isCurrent ?? false;
    unawaited(manterTela(ativo && naFrente));
  }

  Future<void> manterTela(bool valor) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await tela.invokeMethod<void>('manterTela', valor);
      } catch (_) {}
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ativo = state == AppLifecycleState.resumed;
    unawaited(manterTela(ativo && naFrente));
  }

  String passoId(int i) => passos[i].id.toString();
  Future<void> carregar() async {
    if (mounted) {
      setState(() {
        carregando = true;
        erro = null;
      });
    }
    try {
      final receita = await Modular.get<OrganizacaoRepository>().receita(
        widget.receita.id!,
      );
      final salvo = await sessao.storage.read(key: chave);
      final estado = salvo == null
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(salvo) as Map);
      if (!mounted) return;
      passos = receita.passos ?? [];
      final ids = {for (var i = 0; i < passos.length; i++) passoId(i)};
      concluidos = ((estado['concluidos'] as List?) ?? [])
          .cast<String>()
          .toSet()
          .intersection(ids);
      atual = passos.indexWhere((p) => p.id.toString() == estado['atual']);
      if (atual < 0) atual = 0;
    } catch (e) {
      if (mounted) erro = e.toString();
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> salvar() {
    final valor = jsonEncode({
      'concluidos': concluidos.toList(),
      'atual': passos.isEmpty ? null : passoId(atual),
    });
    final tarefa = _gravacao.then(
      (_) => sessao.storage.write(key: chave, value: valor),
    );
    _gravacao = tarefa.catchError((Object _) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar o progresso no aparelho.'),
          ),
        );
      }
    });
    return _gravacao;
  }

  void ir(int indice) {
    setState(() => atual = indice);
    unawaited(salvar());
  }

  Future<void> reiniciar() async {
    final confirma = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reiniciar preparo?'),
        content: const Text(
          'As marcações dos passos serão apagadas. Os temporizadores continuam ativos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
    if (confirma == true && mounted) {
      setState(() {
        concluidos.clear();
        atual = 0;
      });
      await salvar();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(manterTela(false));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.receita.titulo ?? 'Preparo guiado'),
      actions: [
        IconButton(
          tooltip: 'Reiniciar preparo',
          onPressed: carregando || passos.isEmpty ? null : reiniciar,
          icon: const Icon(Icons.restart_alt),
        ),
        IconButton(
          tooltip: 'Temporizadores',
          icon: const Icon(Icons.timer),
          onPressed: () async {
            naFrente = false;
            await manterTela(false);
            await Modular.to.pushNamed('/temporizadores/');
            naFrente = true;
            if (mounted && ativo) await manterTela(true);
          },
        ),
      ],
    ),
    body: SafeArea(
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
          : passos.isEmpty
          ? const Center(
              child: Text(
                'Cadastre os passos da receita para iniciar o preparo guiado.',
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${concluidos.length} de ${passos.length} passos concluídos',
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: concluidos.length / passos.length,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Passo ${atual + 1} de ${passos.length}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          passos[atual].item,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontSize: 26, height: 1.5),
                        ),
                        const SizedBox(height: 24),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Passo concluído'),
                          value: concluidos.contains(passoId(atual)),
                          onChanged: (v) {
                            setState(() {
                              if (v == true) {
                                concluidos.add(passoId(atual));
                              } else {
                                concluidos.remove(passoId(atual));
                              }
                            });
                            unawaited(salvar());
                          },
                        ),
                        OutlinedButton.icon(
                          onPressed: () => criarTemporizador(
                            context,
                            titulo:
                                '${widget.receita.titulo ?? 'Receita'} · Passo ${atual + 1}',
                          ),
                          icon: const Icon(Icons.add_alarm),
                          label: const Text('Iniciar temporizador deste passo'),
                        ),
                        if (concluidos.length == passos.length)
                          const Card(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Text(
                                'Preparo concluído. Bom apetite!',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: atual == 0 ? null : () => ir(atual - 1),
                          icon: const Icon(Icons.chevron_left),
                          label: const Text('Anterior'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: atual == passos.length - 1
                              ? null
                              : () => ir(atual + 1),
                          icon: const Icon(Icons.chevron_right),
                          label: const Text('Próximo'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    ),
  );
}
