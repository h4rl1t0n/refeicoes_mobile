import '../../config/theme/components/avatar_usuario.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/chat_realtime.dart';
import '../../models/chat/chat_models.dart';
import '../../models/receita/receita_response_dto.dart';
import '../../repository/chat/chat_repository.dart';
import 'chat_args.dart';
import 'nova_conversa_dialog.dart';

class ConversasPage extends StatefulWidget {
  final ReceitaResponseDTO? compartilhar;
  const ConversasPage({super.key, this.compartilhar});
  @override
  State<ConversasPage> createState() => _ConversasPageState();
}

class _ConversasPageState extends State<ConversasPage> {
  final repo = Modular.get<ChatRepository>();
  final realtime = Modular.get<ChatRealtime>();
  StreamSubscription<ChatSinal>? _assinatura;
  List<ChatConversa> lista = [];
  bool carregando = true, ocupado = false, refazer = false, temMais = false;
  int pagina = 0;
  String? erro;
  @override
  void initState() {
    super.initState();
    _assinatura = realtime.eventos.listen((_) => carregar());
    realtime.iniciar();
    carregar();
  }

  Future<void> carregar({bool mais = false}) async {
    if (ocupado) {
      if (!mais) refazer = true;
      return;
    }
    ocupado = true;
    if (mounted) setState(() => erro = null);
    try {
      final dados = await repo.conversas(pagina: mais ? pagina + 1 : 0);
      if (!mounted) return;
      setState(() {
        final mapa = {
          for (final c in lista) c.id: c,
          for (final c in dados) c.id: c,
        };
        lista = mapa.values.toList()
          ..sort((a, b) {
            final ordem = b.atualizadoEm.compareTo(a.atualizadoEm);
            return ordem == 0 ? b.id.compareTo(a.id) : ordem;
          });
        if (mais) {
          pagina++;
          temMais = dados.length == 30;
        } else if (pagina == 0) {
          temMais = dados.length == 30;
        }
      });
      realtime.atualizarTotal();
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      ocupado = false;
      if (mounted) setState(() => carregando = false);
      if (refazer && mounted) {
        refazer = false;
        carregar();
      }
    }
  }

  Future<void> abrir(ChatConversa conversa) async {
    await Modular.to.pushNamed(
      '/chat/',
      arguments: ChatArgs(conversa, compartilhar: widget.compartilhar),
    );
    if (mounted) carregar();
  }

  Future<void> nova() async {
    final conversa = await showDialog<ChatConversa>(
      context: context,
      builder: (_) => const NovaConversaDialog(),
    );
    if (conversa != null && mounted) await abrir(conversa);
  }

  @override
  void dispose() {
    _assinatura?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.compartilhar == null ? 'Conversas' : 'Enviar receita para...',
      ),
      actions: [
        IconButton(
          tooltip: 'Atualizar conversas',
          onPressed: () => carregar(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: () => carregar(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          children: [
            ListenableBuilder(
              listenable: realtime,
              builder: (context, _) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    Icon(
                      realtime.conectado ? Icons.wifi : Icons.sync,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      realtime.conectado
                          ? 'Atualização em tempo real'
                          : 'Reconectando ao chat...',
                    ),
                  ],
                ),
              ),
            ),
            if (widget.compartilhar != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restaurant_menu),
                  title: Text(widget.compartilhar!.titulo ?? 'Receita'),
                  subtitle: const Text(
                    'Escolha uma conversa ou inicie uma nova.',
                  ),
                ),
              ),
            if (carregando) const Center(child: CircularProgressIndicator()),
            if (erro != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(erro!),
                      TextButton(
                        onPressed: () => carregar(),
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                ),
              ),
            if (!carregando && erro == null && lista.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(Icons.chat, size: 44),
                      SizedBox(height: 16),
                      Text(
                        'Compartilhe receitas e converse sobre seus sabores favoritos. Comece uma nova conversa.',
                      ),
                    ],
                  ),
                ),
              ),
            for (final conversa in lista)
              Card(
                key: ValueKey(conversa.id),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: AvatarUsuario(
                    nome: conversa.pessoa.nome,
                    fotoUrl: conversa.pessoa.fotoUrl,
                  ),
                  title: Row(
                    children: [
                      Expanded(child: Text(conversa.pessoa.nome)),
                      if (conversa.silenciada)
                        const Tooltip(
                          message: 'Conversa silenciada',
                          child: Icon(Icons.notifications_off, size: 18),
                        ),
                    ],
                  ),
                  subtitle: Text(
                    conversa.ultimaMensagem?.resumo ?? 'Diga olá!',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: conversa.naoLidas == 0
                      ? const Icon(Icons.chevron_right)
                      : Badge(
                          label: Text(
                            conversa.naoLidas > 99
                                ? '99+'
                                : '${conversa.naoLidas}',
                          ),
                        ),
                  onTap: () => abrir(conversa),
                ),
              ),
            if (temMais)
              TextButton(
                onPressed: ocupado ? null : () => carregar(mais: true),
                child: const Text('Carregar mais conversas'),
              ),
          ],
        ),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: nova,
      icon: const Icon(Icons.edit),
      label: const Text('Nova conversa'),
    ),
  );
}
