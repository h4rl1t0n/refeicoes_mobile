import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../models/chat/chat_models.dart';
import '../repository/chat/chat_repository.dart';
import 'sessao_service.dart';

class ChatRealtime extends ChangeNotifier with WidgetsBindingObserver {
  final SessaoService sessao;
  final ChatRepository repo;
  final _eventos = StreamController<ChatSinal>.broadcast();
  Stream<ChatSinal> get eventos => _eventos.stream;
  WebSocket? _socket;
  Timer? _retentar, _debounce;
  bool conectado = false,
      _conectando = false,
      _ativo = true,
      _disposed = false,
      _buscando = false,
      _refazer = false;
  int naoLidas = 0, _geracao = 0, _tentativas = 0;
  String? _token;
  ChatRealtime(this.sessao, this.repo) {
    WidgetsBinding.instance.addObserver(this);
    sessao.addListener(_sessaoMudou);
    _sessaoMudou();
  }
  void _sessaoMudou() {
    if (_token == sessao.token) return;
    _token = sessao.token;
    _fechar();
    naoLidas = 0;
    _tentativas = 0;
    _avisar();
    if (sessao.autenticado && _ativo) _conectar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _ativo = state == AppLifecycleState.resumed;
    if (_ativo) {
      _conectar();
      atualizarTotal();
    } else {
      _fechar();
      _avisar();
    }
  }

  void iniciar() {
    if (!_disposed && _ativo && sessao.autenticado) {
      _conectar();
      atualizarTotal();
    }
  }

  Future<void> _conectar() async {
    if (_disposed ||
        !_ativo ||
        !sessao.autenticado ||
        _conectando ||
        _socket != null) {
      return;
    }
    _retentar?.cancel();
    _conectando = true;
    final geracao = _geracao;
    final token = sessao.token;
    bool abandonada = false;
    try {
      final http = Uri.parse(repo.client.options.baseUrl).resolve('chat/ws');
      final uri = http.replace(scheme: http.scheme == 'https' ? 'wss' : 'ws');
      final abertura = WebSocket.connect(
        uri.toString(),
        headers: {'Authorization': 'Bearer $token'},
      );
      unawaited(
        abertura.then((socket) {
          if (abandonada || _disposed || geracao != _geracao) socket.close();
        }, onError: (Object e, StackTrace s) {}),
      );
      final socket = await abertura.timeout(const Duration(seconds: 10));
      if (_disposed || geracao != _geracao || token != sessao.token) {
        await socket.close();
        return;
      }
      _socket = socket;
      socket.pingInterval = const Duration(seconds: 25);
      _conectando = false;
      conectado = true;
      _tentativas = 0;
      _avisar();
      _eventos.add(const ChatSinal('reconectado'));
      atualizarTotal();
      socket.listen(
        (raw) {
          if (_disposed || geracao != _geracao) return;
          try {
            final j = jsonDecode(raw as String) as Map<String, dynamic>;
            final tipo = j['tipo'] as String;
            if (tipo == 'mensagem' || tipo == 'conversa' || tipo == 'leitura') {
              _eventos.add(ChatSinal(tipo, (j['conversaId'] as num?)?.toInt()));
              _debounce?.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 200),
                atualizarTotal,
              );
            }
          } catch (_) {}
        },
        onDone: () => _caiu(geracao),
        onError: (Object e) => _caiu(geracao),
        cancelOnError: true,
      );
    } catch (_) {
      abandonada = true;
      _caiu(geracao);
    }
  }

  void _caiu(int geracao) {
    if (_disposed || geracao != _geracao) return;
    _fechar();
    _avisar();
    if (_ativo && sessao.autenticado) {
      final segundos = min(30, 1 << min(_tentativas++, 5));
      _retentar = Timer(Duration(seconds: segundos), _conectar);
    }
  }

  void _fechar() {
    _geracao++;
    _retentar?.cancel();
    _debounce?.cancel();
    final socket = _socket;
    _socket = null;
    _conectando = false;
    conectado = false;
    if (socket != null) unawaited(socket.close());
  }

  Future<void> atualizarTotal() async {
    if (_disposed || !_ativo || !sessao.autenticado) return;
    if (_buscando) {
      _refazer = true;
      return;
    }
    _buscando = true;
    final token = sessao.token;
    try {
      final total = await repo.total();
      if (!_disposed && token == sessao.token) {
        naoLidas = total;
        _avisar();
      }
    } catch (_) {
    } finally {
      _buscando = false;
      if (_refazer) {
        _refazer = false;
        atualizarTotal();
      }
    }
  }

  void mudou(int conversa) {
    if (!_disposed) {
      _eventos.add(ChatSinal('local', conversa));
      atualizarTotal();
    }
  }

  void _avisar() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _fechar();
    WidgetsBinding.instance.removeObserver(this);
    sessao.removeListener(_sessaoMudou);
    _eventos.close();
    super.dispose();
  }
}
