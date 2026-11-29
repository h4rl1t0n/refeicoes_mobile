import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/cozinha/temporizador.dart';
import 'notificacoes_service.dart';
import 'sessao_service.dart';

class CozinhaTimers extends ChangeNotifier with WidgetsBindingObserver {
  static final instance = CozinhaTimers._();
  CozinhaTimers._();
  final _locais = FlutterLocalNotificationsPlugin();
  SessaoService? _sessao;
  int? _usuario;
  List<Temporizador> itens = [];
  Future<void> _fila = Future.value();
  Timer? _ticker;
  String? erro;
  bool get android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Future<void> _executar(Future<void> Function() acao) {
    final tarefa = _fila.then((_) => acao());
    _fila = tarefa.then((_) {}, onError: (Object _, StackTrace _) {});
    return tarefa;
  }

  void vincular(SessaoService sessao) {
    if (_sessao != null) return;
    _sessao = sessao;
    WidgetsBinding.instance.addObserver(this);
    sessao.addListener(_mudou);
    _mudou();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (itens.isNotEmpty) notifyListeners();
    });
  }

  void _mudou() {
    final id = _sessao!.autenticado ? (_sessao!.usuario?['id'] as int?) : null;
    if (id == _usuario) return;
    final anteriores = List<Temporizador>.of(itens);
    _usuario = id;
    itens = [];
    erro = null;
    notifyListeners();
    unawaited(
      _executar(() async {
        if (android) {
          for (final timer in anteriores) {
            await _locais.cancel(id: timer.id);
          }
        }
        if (id == null) return;
        final salvo = await _sessao!.storage.read(key: 'cozinha_timers_$id');
        final lista = salvo == null
            ? <Temporizador>[]
            : (jsonDecode(salvo) as List)
                  .map(
                    (j) => Temporizador.fromJson(
                      Map<String, dynamic>.from(j as Map),
                    ),
                  )
                  .toList();
        if (id != _usuario) return;
        itens = lista;
        notifyListeners();
        if (android) await _reagendar(id);
      }).catchError((Object _) {
        erro = 'Não foi possível restaurar os temporizadores.';
        notifyListeners();
      }),
    );
  }

  Future<void> _salvar(int id) => _sessao!.storage.write(
    key: 'cozinha_timers_$id',
    value: jsonEncode(itens.map((t) => t.toJson()).toList()),
  );
  Future<void> _agendar(Temporizador timer, int usuario) async {
    if (!timer.fim.isAfter(DateTime.now())) return;
    final plugin = _locais
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()!;
    final podeExato = await plugin.canScheduleExactNotifications() ?? false;
    await plugin.createNotificationChannel(
      const AndroidNotificationChannel(
        'cozinha_timers',
        'Temporizadores',
        description: 'Avisos de forno, descanso e cozimento',
        importance: Importance.max,
      ),
    );
    await _locais.zonedSchedule(
      id: timer.id,
      scheduledDate: tz.TZDateTime.from(timer.fim, tz.UTC),
      title: 'Tempo concluído',
      body: timer.titulo,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'cozinha_timers',
          'Temporizadores',
          channelDescription: 'Avisos de forno, descanso e cozimento',
          icon: 'ic_notificacao',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: timer.exato && podeExato
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
      payload: jsonEncode({'tipo': 'temporizador', 'usuarioId': '$usuario'}),
    );
  }

  Future<void> adicionar(String titulo, Duration duracao) {
    final solicitante = _usuario;
    return _executar(() async {
      final usuario = solicitante;
      if (usuario == null ||
          usuario != _usuario ||
          _sessao?.autenticado != true) {
        throw Exception('Entre na sua conta para criar temporizadores.');
      }
      if (duracao <= Duration.zero || duracao > const Duration(hours: 24)) {
        throw Exception('Informe um tempo de até 24 horas.');
      }
      if (itens.length >= 10) {
        throw Exception(
          'Remova um temporizador antes de criar outro (limite de 10).',
        );
      }
      if (!android) {
        throw Exception(
          'Os avisos de temporizadores estão disponíveis no Android.',
        );
      }
      await NotificacoesService.instance.prepararLocais();
      final plugin = _locais
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()!;
      final permitido = await plugin.requestNotificationsPermission() ?? false;
      if (!permitido) {
        throw Exception(
          'Permita as notificações nas configurações do Android para receber o aviso.',
        );
      }
      bool exato = await plugin.canScheduleExactNotifications() ?? false;
      if (!exato) exato = await plugin.requestExactAlarmsPermission() ?? false;
      if (usuario != _usuario) {
        throw Exception('A conta mudou. Tente novamente.');
      }
      final timer = Temporizador(
        id: 1500000000 + Random.secure().nextInt(500000000),
        titulo: titulo.trim().isEmpty ? 'Temporizador' : titulo.trim(),
        fim: DateTime.now().add(duracao),
        exato: exato,
      );
      await _agendar(timer, usuario);
      if (usuario != _usuario) {
        await _locais.cancel(id: timer.id);
        return;
      }
      itens = [...itens, timer];
      try {
        await _salvar(usuario);
      } catch (_) {
        itens.removeWhere((i) => i.id == timer.id);
        await _locais.cancel(id: timer.id);
        rethrow;
      }
      erro = null;
      notifyListeners();
    }).catchError((Object e) {
      erro = e.toString();
      notifyListeners();
      throw e;
    });
  }

  Future<void> remover(Temporizador timer) => _executar(() async {
    final usuario = _usuario;
    if (usuario == null) return;
    if (android) await _locais.cancel(id: timer.id);
    if (usuario != _usuario) return;
    itens = itens.where((i) => i.id != timer.id).toList();
    await _salvar(usuario);
    erro = null;
    notifyListeners();
  });
  Future<void> _reagendar(int usuario) async {
    if (usuario != _usuario || itens.isEmpty) return;
    await NotificacoesService.instance.prepararLocais();
    final exato =
        await _locais
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()!
            .canScheduleExactNotifications() ??
        false;
    final atualizados = itens
        .map(
          (t) => t.fim.isAfter(DateTime.now())
              ? Temporizador(
                  id: t.id,
                  titulo: t.titulo,
                  fim: t.fim,
                  exato: exato,
                )
              : t,
        )
        .toList();
    for (final timer in atualizados) {
      if (usuario != _usuario) return;
      if (timer.fim.isAfter(DateTime.now())) await _agendar(timer, usuario);
    }
    if (usuario == _usuario) {
      itens = atualizados;
      await _salvar(usuario);
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final usuario = _usuario;
    if (state == AppLifecycleState.resumed && android && usuario != null) {
      unawaited(
        _executar(() => _reagendar(usuario)).catchError((Object _) {
          erro = 'Não foi possível atualizar os avisos dos temporizadores.';
          notifyListeners();
        }),
      );
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _sessao?.removeListener(_mudou);
    super.dispose();
  }
}
