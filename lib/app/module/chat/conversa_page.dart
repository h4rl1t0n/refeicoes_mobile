import '../../config/theme/components/avatar_usuario.dart';

import 'dart:async';
import 'dart:math';
import 'dart:io';

import 'package:image_picker/image_picker.dart';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app_module.dart';
import '../../config/theme/components/imagem_remota.dart';
import '../../core/chat_realtime.dart';
import '../../core/sessao_service.dart';
import '../../models/chat/chat_models.dart';
import '../../models/receita/receita_response_dto.dart';
import '../../repository/chat/chat_repository.dart';
import 'chat_args.dart';
import 'selecionar_receita_chat.dart';
import 'foto_chat.dart';

class ConversaPage extends StatefulWidget {
  final ChatArgs args;
  const ConversaPage({super.key, required this.args});
  @override
  State<ConversaPage> createState() => _ConversaPageState();
}

class _ConversaPageState extends State<ConversaPage>
    with WidgetsBindingObserver {
  final repo = Modular.get<ChatRepository>(),
      realtime = Modular.get<ChatRealtime>();
  final sessao = Modular.get<SessaoService>();
  final texto = TextEditingController(), scroll = ScrollController();
  StreamSubscription<ChatSinal>? assinatura;
  late ChatConversa conversa;
  ReceitaResponseDTO? receita;
  XFile? foto;
  ChatMensagem? respondendo;
  bool escolhendoFoto = false, mutando = false;
  List<ChatMensagem> mensagens = [];
  bool carregando = true,
      enviando = false,
      mais = false,
      temMais = false,
      sincronizando = false,
      repetir = false,
      lendo = false,
      ativo = true,
      novas = false;
  String? erro, erroEnvio, clientePendente;
  int ultimaMarcada = 0, ultimaSincronizada = 0;
  @override
  void initState() {
    super.initState();
    conversa = widget.args.conversa;
    receita = widget.args.compartilhar;
    WidgetsBinding.instance.addObserver(this);
    scroll.addListener(_rolou);
    assinatura = realtime.eventos.listen((evento) {
      if (evento.conversaId == null || evento.conversaId == conversa.id) {
        sincronizar();
      }
    });
    realtime.iniciar();
    sincronizar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ativo = state == AppLifecycleState.resumed;
    if (ativo) {
      sincronizar();
    }
  }

  bool get pertoDoFim => !scroll.hasClients || scroll.position.pixels < 160;
  bool get visivel => ativo && (ModalRoute.of(context)?.isCurrent ?? false);
  void _rolou() {
    if (pertoDoFim) {
      if (novas) {
        setState(() => novas = false);
      }
      _marcar();
    }
  }

  Future<void> sincronizar() async {
    if (sincronizando || mais) {
      repetir = true;
      return;
    }
    sincronizando = true;
    try {
      final dados = await repo.mensagens(conversa.id);
      final resumo = await repo.conversa(conversa.id);
      if (!mounted) {
        return;
      }
      final fim = pertoDoFim;
      final haNovas =
          dados.isNotEmpty &&
          (mensagens.isEmpty || dados.first.id > mensagens.first.id);
      setState(() {
        final haLacuna =
            mensagens.isNotEmpty &&
            dados.isNotEmpty &&
            dados.last.id > mensagens.first.id;
        if (mensagens.isEmpty || haLacuna) {
          mensagens = dados;
          temMais = dados.length == 50;
        } else {
          final mapa = {
            for (final m in mensagens) m.id: m,
            for (final m in dados) m.id: m,
          };
          mensagens = mapa.values.toList()
            ..sort((a, b) => b.id.compareTo(a.id));
        }
        if (dados.isNotEmpty) {
          ultimaSincronizada = dados.first.id;
        }
        conversa = resumo;
        erro = null;
        if (!fim && haNovas) {
          novas = true;
        }
      });
      if (fim) {
        await _marcar();
      }
    } catch (e) {
      if (mounted) {
        setState(() => erro = e.toString());
      }
    } finally {
      sincronizando = false;
      if (mounted) {
        setState(() => carregando = false);
      }
      if (repetir && mounted) {
        repetir = false;
        sincronizar();
      }
    }
  }

  Future<void> carregarMais() async {
    if (mais || sincronizando || mensagens.isEmpty) {
      return;
    }
    setState(() => mais = true);
    try {
      final dados = await repo.mensagens(conversa.id, antes: mensagens.last.id);
      if (mounted) {
        setState(() {
          final mapa = {
            for (final m in mensagens) m.id: m,
            for (final m in dados) m.id: m,
          };
          mensagens = mapa.values.toList()
            ..sort((a, b) => b.id.compareTo(a.id));
          temMais = dados.length == 50;
        });
      }
    } catch (e) {
      avisar(e.toString());
    } finally {
      if (mounted) {
        setState(() => mais = false);
      }
      if (repetir && mounted) {
        repetir = false;
        sincronizar();
      }
    }
  }

  Future<void> _marcar() async {
    if (!mounted || !visivel || !pertoDoFim || lendo || mensagens.isEmpty) {
      return;
    }
    final ultima = ultimaSincronizada;
    if (ultima <= ultimaMarcada) {
      return;
    }
    lendo = true;
    bool sucesso = false;
    try {
      await repo.ler(conversa.id, ultima);
      ultimaMarcada = ultima;
      sucesso = true;
      realtime.atualizarTotal();
    } catch (_) {
    } finally {
      lendo = false;
      if (sucesso && mounted && ultimaSincronizada > ultimaMarcada) {
        unawaited(_marcar());
      }
    }
  }

  String uuid() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final h = bytes.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  Future<void> enviar() async {
    if (enviando ||
        escolhendoFoto ||
        (texto.text.trim().isEmpty && receita == null && foto == null)) {
      return;
    }
    final id = clientePendente ??= uuid();
    setState(() {
      enviando = true;
      erroEnvio = null;
    });
    try {
      final mensagem = foto != null
          ? await repo.enviarFoto(
              conversa.id,
              clienteId: id,
              foto: foto!,
              texto: texto.text.trim(),
              respostaId: respondendo?.id,
            )
          : await repo.enviar(
              conversa.id,
              clienteId: id,
              texto: texto.text.trim(),
              receitaId: receita?.id,
              respostaId: respondendo?.id,
            );
      if (!mounted) {
        return;
      }
      setState(() {
        final mapa = {
          for (final m in mensagens) m.id: m,
          mensagem.id: mensagem,
        };
        mensagens = mapa.values.toList()..sort((a, b) => b.id.compareTo(a.id));
        texto.clear();
        receita = null;
        foto = null;
        respondendo = null;
        clientePendente = null;
      });
      realtime.mudou(conversa.id);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients) {
          scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
      await _marcar();
    } catch (e) {
      if (mounted) {
        setState(() => erroEnvio = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => enviando = false);
      }
    }
  }

  Future<void> escolherReceita() async {
    final escolhida = await showDialog<ReceitaResponseDTO>(
      context: context,
      builder: (_) => const SelecionarReceitaChat(),
    );
    if (escolhida != null && mounted) {
      setState(() {
        receita = escolhida;
        foto = null;
        clientePendente = null;
        erroEnvio = null;
      });
    }
  }

  Future<void> escolherFoto() async {
    if (enviando || escolhendoFoto) return;
    final origem = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (origem == null || !mounted) return;
    setState(() => escolhendoFoto = true);
    try {
      final escolhida = await ImagePicker().pickImage(
        source: origem,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (escolhida != null && mounted) {
        if (await escolhida.length() > 8 * 1024 * 1024) {
          throw const ChatException('Escolha uma foto de até 8 MB.');
        }
        if (mounted) {
          setState(() {
            foto = escolhida;
            receita = null;
            clientePendente = null;
            erroEnvio = null;
          });
        }
      }
    } catch (_) {
      avisar(
        'Não foi possível selecionar a foto. Verifique a permissão da câmera ou galeria e tente novamente.',
      );
    } finally {
      if (mounted) setState(() => escolhendoFoto = false);
    }
  }

  Future<void> silenciar() async {
    if (mutando) return;
    setState(() => mutando = true);
    try {
      final atual = await repo.silenciar(conversa.id, !conversa.silenciada);
      if (mounted) {
        setState(() => conversa = atual);
        realtime.mudou(conversa.id);
        avisar(
          atual.silenciada
              ? 'Conversa silenciada. Você continuará recebendo as mensagens.'
              : 'Notificações da conversa ativadas.',
        );
      }
    } catch (e) {
      avisar(e.toString());
    } finally {
      if (mounted) setState(() => mutando = false);
    }
  }

  void responder(ChatMensagem mensagem) {
    if (enviando || escolhendoFoto) return;
    setState(() {
      respondendo = mensagem;
      clientePendente = null;
      erroEnvio = null;
    });
  }

  Future<void> abrirReceita(ChatReceita cartao) async {
    if (!cartao.disponivel) {
      avisar('Esta receita não está mais disponível.');
      return;
    }
    try {
      final atual = await repo.receita(cartao.id);
      if (mounted) {
        await Modular.to.pushNamed(routeReceitaRefeicao, arguments: atual);
        if (mounted) {
          sincronizar();
        }
      }
    } catch (e) {
      avisar(e.toString());
    }
  }

  void avisar(String mensagem) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensagem)));
    }
  }

  @override
  void dispose() {
    assinatura?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    texto.dispose();
    scroll.dispose();
    super.dispose();
  }

  Widget bolha(ChatMensagem mensagem) {
    final minha = mensagem.remetenteId == sessao.usuario?['id'];
    final cores = Theme.of(context).colorScheme;
    final hora = mensagem.criadaEm.toLocal();
    final cartao = mensagem.receita;
    return Align(
      alignment: minha ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: min(420, MediaQuery.sizeOf(context).width * .82),
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: minha
                ? cores.primaryContainer
                : cores.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mensagem.resposta case final resposta?)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: cores.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border(
                      left: BorderSide(color: cores.primary, width: 3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resposta.remetenteId == sessao.usuario?['id']
                            ? 'Você'
                            : conversa.pessoa.nome,
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Text(
                        resposta.resumo,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              if (mensagem.fotoUrl != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: FotoChat(
                    conversaId: conversa.id,
                    mensagemId: mensagem.id,
                  ),
                ),
              if (cartao != null)
                InkWell(
                  onTap: cartao.disponivel ? () => abrirReceita(cartao) : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          height: 140,
                          child: ImagemRemota(url: cartao.imagemUrl),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.restaurant_menu, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cartao.titulo,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        cartao.disponivel
                            ? 'Toque para abrir a receita'
                            : 'Receita não disponível',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              if (mensagem.texto?.isNotEmpty ?? false)
                SelectableText(
                  mensagem.texto!,
                  style: TextStyle(color: cores.onSurface),
                ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${hora.day.toString().padLeft(2, '0')}/${hora.month.toString().padLeft(2, '0')} · ${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  if (minha) ...[
                    const SizedBox(width: 6),
                    Icon(
                      mensagem.id <= conversa.ultimaLidaPeloOutro
                          ? Icons.done_all
                          : Icons.check,
                      size: 15,
                      color: cores.primary,
                    ),
                  ],
                  IconButton(
                    tooltip: 'Responder mensagem',
                    onPressed: enviando ? null : () => responder(mensagem),
                    icon: const Icon(Icons.reply, size: 18),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          AvatarUsuario(
            nome: conversa.pessoa.nome,
            fotoUrl: conversa.pessoa.fotoUrl,
            tamanho: 36,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(conversa.pessoa.nome),
                ListenableBuilder(
                  listenable: realtime,
                  builder: (context, _) => Text(
                    realtime.conectado
                        ? 'Conversa em tempo real'
                        : 'Reconectando...',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: conversa.silenciada
              ? 'Ativar notificações'
              : 'Silenciar conversa',
          onPressed: mutando ? null : silenciar,
          icon: Icon(
            conversa.silenciada
                ? Icons.notifications_off
                : Icons.notifications_active,
          ),
        ),
        IconButton(
          tooltip: 'Atualizar conversa',
          onPressed: sincronizar,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          if (erro != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(child: Text(erro!)),
                  TextButton(
                    onPressed: sincronizar,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: carregando
                ? const Center(child: CircularProgressIndicator())
                : mensagens.isEmpty
                ? const Center(child: Text('A conversa começa com um olá.'))
                : ListView.builder(
                    controller: scroll,
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: mensagens.length + (temMais ? 1 : 0),
                    itemBuilder: (context, index) => index == mensagens.length
                        ? Center(
                            child: TextButton(
                              onPressed: mais ? null : carregarMais,
                              child: Text(
                                mais
                                    ? 'Carregando...'
                                    : 'Carregar mensagens anteriores',
                              ),
                            ),
                          )
                        : KeyedSubtree(
                            key: ValueKey(mensagens[index].id),
                            child: bolha(mensagens[index]),
                          ),
                  ),
          ),
          if (novas)
            TextButton.icon(
              onPressed: () async {
                if (scroll.hasClients) {
                  await scroll.animateTo(
                    0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                  );
                }
                if (mounted) {
                  setState(() => novas = false);
                  _marcar();
                }
              },
              icon: const Icon(Icons.arrow_downward),
              label: const Text('Ir para as novas mensagens'),
            ),
          if (respondendo != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: ListTile(
                leading: const Icon(Icons.reply),
                title: Text(
                  'Respondendo a ${respondendo!.remetenteId == sessao.usuario?['id'] ? 'você' : conversa.pessoa.nome}',
                ),
                subtitle: Text(
                  respondendo!.resumo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Cancelar resposta',
                  onPressed: enviando
                      ? null
                      : () => setState(() {
                          respondendo = null;
                          clientePendente = null;
                        }),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          if (foto != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: ListTile(
                leading: Image.file(
                  File(foto!.path),
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                ),
                title: const Text('Foto pronta para enviar'),
                trailing: IconButton(
                  tooltip: 'Remover foto',
                  onPressed: enviando
                      ? null
                      : () => setState(() {
                          foto = null;
                          clientePendente = null;
                        }),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          if (receita != null)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: ListTile(
                leading: const Icon(Icons.restaurant_menu),
                title: Text(
                  receita!.titulo ?? 'Receita',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: const Text('Será enviada junto da mensagem'),
                trailing: IconButton(
                  tooltip: 'Remover receita',
                  onPressed: enviando
                      ? null
                      : () => setState(() {
                          receita = null;
                          clientePendente = null;
                        }),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
          if (erroEnvio != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                '$erroEnvio Toque em enviar para tentar novamente.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Compartilhar receita',
                  onPressed: enviando || escolhendoFoto
                      ? null
                      : escolherReceita,
                  icon: const Icon(Icons.restaurant_menu),
                ),
                IconButton(
                  tooltip: 'Enviar foto',
                  onPressed: enviando || escolhendoFoto ? null : escolherFoto,
                  icon: const Icon(Icons.add_a_photo),
                ),
                Expanded(
                  child: TextField(
                    controller: texto,
                    enabled: !enviando,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 4000,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) {
                      clientePendente = null;
                    },
                    decoration: const InputDecoration(
                      hintText: 'Escreva uma mensagem...',
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Enviar mensagem',
                  onPressed: enviando || escolhendoFoto ? null : enviar,
                  icon: enviando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
