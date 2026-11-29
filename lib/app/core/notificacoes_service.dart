import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../firebase_options.dart';
import '../module/chat/chat_args.dart';
import '../repository/chat/chat_repository.dart';
import '../repository/notificacoes/dispositivo_push_repository.dart';
import 'notificacao_destino.dart';
import 'sessao_service.dart';

@pragma('vm:entry-point')
Future<void> receberMensagemEmSegundoPlano(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
  // Mensagens com notification são exibidas pelo próprio FCM no Android.
  // Não exibir novamente aqui, para evitar notificações duplicadas.
}

class NotificacoesService extends ChangeNotifier with WidgetsBindingObserver {
  static final instance = NotificacoesService._();
  NotificacoesService._();
  bool get android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final _locais = FlutterLocalNotificationsPlugin();
  late final _api = DispositivoPushRepository();
  Future<void> _registroFila = Future.value();
  String? _ultimaSessaoRegistrada, _ultimoTokenRegistrado, _sessaoAnterior;
  bool registrado = false;
  SessaoService? _sessao;
  String? token, erro;
  AuthorizationStatus? permissao;
  bool inicializado = false, _pronto = false, _abrindo = false;
  Object? _usuario;
  Map<String, dynamic>? _pendente;
  Future<void> _fila = Future.value();
  Future<void>? _inicializacao;
  String? _sessaoRegistro;
  bool _desregistrando = false;
  final _recebidas = <String>{};

  Future<void>? _locaisProntos;
  Future<void> prepararLocais() async {
    final tarefa = _locaisProntos ??= _prepararLocais();
    try {
      await tarefa;
    } catch (_) {
      if (identical(tarefa, _locaisProntos)) _locaisProntos = null;
      rethrow;
    }
  }

  Future<void> _prepararLocais() async {
    await _locais.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notificacao'),
      ),
      onDidReceiveNotificationResponse: (resposta) {
        _abrirPayload(resposta.payload);
      },
    );
    await _locais
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!
        .createNotificationChannel(
          const AndroidNotificationChannel(
            'mensagens',
            'Mensagens',
            description: 'Novas mensagens e receitas compartilhadas',
            importance: Importance.high,
          ),
        );
  }

  Future<void> inicializar() async {
    if (!android || inicializado) return;
    final tarefa = _inicializacao ??= _inicializar();
    await tarefa;
    if (identical(_inicializacao, tarefa)) _inicializacao = null;
  }

  Future<void> _inicializar() async {
    if (!android || inicializado) return;
    try {
      await prepararLocais();
      await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
      await FirebaseMessaging.instance.setAutoInitEnabled(false);
      FirebaseMessaging.onBackgroundMessage(receberMensagemEmSegundoPlano);
      final inicial = await FirebaseMessaging.instance.getInitialMessage();
      if (inicial != null) _pendente = inicial.data;
      final local = await _locais.getNotificationAppLaunchDetails();
      if (local?.didNotificationLaunchApp == true) {
        _abrirPayload(local?.notificationResponse?.payload);
      }
      permissao = (await FirebaseMessaging.instance.getNotificationSettings())
          .authorizationStatus;
      FirebaseMessaging.onMessage.listen((mensagem) {
        unawaited(_receber(mensagem).catchError((Object _) {}));
      });
      FirebaseMessaging.onMessageOpenedApp.listen(
        (mensagem) => _guardar(mensagem.data),
      );
      FirebaseMessaging.instance.onRegistered.listen(
        (novo) {
          if (!_desregistrando &&
              _sessao?.autenticado == true &&
              _sessaoRegistro == _sessao?.token &&
              permissao == AuthorizationStatus.authorized) {
            token = novo;
            unawaited(_sincronizar(_sessaoRegistro!, novo));
            notifyListeners();
          }
        },
        onError: (Object _) {
          erro = 'Não foi possível registrar as notificações. Tente novamente.';
          notifyListeners();
        },
      );
      FirebaseMessaging.instance.onUnregistered.listen(
        (id) {
          if (_desregistrando || token != id) return;
          final sessaoToken = _sessao?.token;
          token = null;
          registrado = false;
          _ultimaSessaoRegistrada = null;
          _ultimoTokenRegistrado = null;
          if (sessaoToken != null) unawaited(_sincronizar(sessaoToken, null));
          notifyListeners();
        },
        onError: (Object _) {
          erro = 'Não foi possível atualizar o registro das notificações.';
          notifyListeners();
        },
      );
      inicializado = true;
      erro = null;
      WidgetsBinding.instance.addObserver(this);
    } catch (_) {
      erro = 'Não foi possível iniciar as notificações. Tente novamente.';
    }
    notifyListeners();
  }

  void vincular(SessaoService sessao) {
    if (!android || _sessao != null) return;
    _sessao = sessao;
    sessao.addListener(_sessaoMudou);
    _sessaoMudou();
  }

  void _sessaoMudou() {
    final usuario = _sessao!.autenticado ? (_sessao!.usuario?['id']) : null;
    if (usuario == _usuario && _sessaoAnterior == _sessao!.token) return;
    final sessaoAnterior = _sessaoAnterior;
    _sessaoAnterior = _sessao!.token;
    final anterior = _usuario;
    _usuario = usuario;
    _sessaoRegistro = null;
    token = null;
    registrado = false;
    if (sessaoAnterior != null) unawaited(_sincronizar(sessaoAnterior, null));
    if (anterior != null) {
      _pendente = null;
      _pronto = false;
    }
    // Serializa exclusão e obtenção de token ao sair ou trocar de conta.
    _fila = _fila
        .then((_) async {
          if (!inicializado) return;
          if (anterior != null) {
            for (final aviso in await _locais.getActiveNotifications()) {
              if (aviso.channelId == 'mensagens' && aviso.id != null) {
                await _locais.cancel(id: aviso.id!, tag: aviso.tag);
              }
            }
            await _desregistrar();
          }
          if (usuario != null && usuario == _usuario) {
            await _atualizar(solicitar: true);
          }
        })
        .catchError((Object _) {
          erro = 'Não foi possível atualizar as notificações. Tente novamente.';
          notifyListeners();
        });
    notifyListeners();
  }

  Future<void> atualizar({bool solicitar = false}) {
    return _fila = _fila.then((_) => _atualizar(solicitar: solicitar));
  }

  Future<void> _desregistrar() async {
    _desregistrando = true;
    _sessaoRegistro = null;
    try {
      await FirebaseMessaging.instance.unregister();
    } finally {
      _desregistrando = false;
    }
  }

  Future<void> _atualizar({bool solicitar = false}) async {
    if (!android) return;
    if (!inicializado) await inicializar();
    if (!inicializado) return;
    final usuario = _usuario;
    final sessaoToken = _sessao?.token;
    if (usuario == null || _sessao?.autenticado != true) return;
    try {
      final settings = solicitar
          ? await FirebaseMessaging.instance.requestPermission()
          : await FirebaseMessaging.instance.getNotificationSettings();
      if (usuario != _usuario ||
          sessaoToken != _sessao?.token ||
          _sessao?.autenticado != true) {
        return;
      }
      permissao = settings.authorizationStatus;
      erro = null;
      if (permissao == AuthorizationStatus.authorized) {
        _sessaoRegistro = sessaoToken;
        // O FID chega pelo onRegistered, inclusive se a instalação já existe.
        await FirebaseMessaging.instance.register();
      } else {
        token = null;
        registrado = false;
        await _desregistrar();
        await _sincronizar(sessaoToken!, null);
      }
    } catch (_) {
      if (usuario == _usuario) erro = 'Não foi possível obter o token. Verifique a conexão e tente novamente.';
    }
    notifyListeners();
  }

  Future<void> _sincronizar(String sessaoToken, String? novo) {
    return _registroFila = _registroFila.then((_) async {
      try {
        if (novo == null) {
          await _api.remover(sessaoToken);
          if (_ultimaSessaoRegistrada == sessaoToken) {
            _ultimaSessaoRegistrada = null;
            _ultimoTokenRegistrado = null;
          }
        } else {
          if (_sessao?.token != sessaoToken ||
              _sessao?.autenticado != true ||
              token != novo) {
            return;
          }
          if (_ultimaSessaoRegistrada != sessaoToken ||
              _ultimoTokenRegistrado != novo) {
            await _api.registrar(sessaoToken, novo);
            _ultimaSessaoRegistrada = sessaoToken;
            _ultimoTokenRegistrado = novo;
          }
        }
        if (_sessao?.token == sessaoToken) registrado = novo != null;
      } catch (_) {
        if (_sessao?.token == sessaoToken) {
          registrado = false;
          erro = 'Não foi possível atualizar o dispositivo na API. Verifique a conexão e tente novamente.';
        }
      }
      notifyListeners();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(atualizar());
  }

  bool _destinatarioValido(Map<String, dynamic> data) {
    return _sessao?.autenticado == true &&
        NotificacaoDestino.pertenceA(data, _usuario);
  }

  Future<void> _receber(RemoteMessage mensagem) async {
    if (!_destinatarioValido(mensagem.data)) return;
    final conversaId = NotificacaoDestino.conversa(mensagem.data);
    if (conversaId != null) {
      try {
        if ((await Modular.get<ChatRepository>().conversa(conversaId))
            .silenciada) {
          return;
        }
      } catch (_) {
        return;
      }
      if (!_destinatarioValido(mensagem.data)) return;
    }
    final id = mensagem.messageId;
    if (id != null && !_recebidas.add(id)) return;
    if (_recebidas.length > 100) _recebidas.remove(_recebidas.first);
    final aviso = mensagem.notification;
    if (aviso == null) return;
    await _locais.show(
      id: (id ?? DateTime.now().toIso8601String()).hashCode & 0x3fffffff,
      title: aviso.title ?? 'Minhas Receitas',
      body: aviso.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'mensagens',
          'Mensagens',
          channelDescription: 'Novas mensagens e receitas compartilhadas',
          icon: 'ic_notificacao',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      payload: jsonEncode(mensagem.data),
    );
  }

  void _abrirPayload(String? payload) {
    if (payload == null) return;
    try {
      _guardar(Map<String, dynamic>.from(jsonDecode(payload) as Map));
    } catch (_) {}
  }

  void _guardar(Map<String, dynamic> data) {
    _pendente = data;
    unawaited(abrirPendente());
  }

  // Chamado após a navegação inicial ou o login, evitando disputar a splash.
  Future<void> pronto() async {
    _pronto = true;
    await abrirPendente();
  }

  Future<void> abrirPendente() async {
    if (!_pronto ||
        _abrindo ||
        _pendente == null ||
        _sessao?.autenticado != true) {
      return;
    }
    final data = _pendente!;
    _pendente = null;
    if (!_destinatarioValido(data)) return;
    if (data['tipo'] == 'temporizador') {
      unawaited(Modular.to.pushNamed('/temporizadores/'));
      return;
    }
    final id = NotificacaoDestino.conversa(data);
    if (id == null) return;
    _abrindo = true;
    final sessaoToken = _sessao!.token;
    try {
      // A API valida se a conversa pertence ao usuário autenticado.
      final conversa = await Modular.get<ChatRepository>().conversa(id);
      if (sessaoToken == _sessao!.token && _sessao!.autenticado) {
        unawaited(
          Modular.to.pushNamed('/chat/', arguments: ChatArgs(conversa)),
        );
      }
    } catch (_) {
      if (sessaoToken == _sessao!.token && _sessao!.autenticado) {
        unawaited(Modular.to.pushNamed('/conversas/'));
      }
    } finally {
      _abrindo = false;
      if (_pendente != null) unawaited(abrirPendente());
    }
  }
}
