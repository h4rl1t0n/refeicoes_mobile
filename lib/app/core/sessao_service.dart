import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SessaoService extends ChangeNotifier {
  final FlutterSecureStorage storage;
  SessaoService({FlutterSecureStorage? storage})
    : storage = storage ?? const FlutterSecureStorage();
  String? token;
  Map<String, dynamic>? usuario;
  DateTime? expiraEm;
  Future<void>? _restauro;
  bool get autenticado =>
      token != null && (expiraEm?.isAfter(DateTime.now()) ?? false);
  Future<void> restaurar() => _restauro ??= _restaurar();
  Future<void> _restaurar() async {
    try {
      final json = await storage.read(key: 'sessao_v1');
      if (json == null) return;
      final data = jsonDecode(json) as Map<String, dynamic>;
      final expira = DateTime.tryParse(data['expiraEm'] as String? ?? '');
      if (expira == null || !expira.isAfter(DateTime.now())) {
        await storage.delete(key: 'sessao_v1');
        return;
      }
      token = data['token'] as String;
      usuario = Map<String, dynamic>.from(data['usuario'] as Map);
      expiraEm = expira;
      notifyListeners();
    } catch (e) {
      _restauro = null;
      rethrow;
    }
  }

  Future<void> salvar(Map<String, dynamic> data) async {
    final novoToken = data['token'] as String;
    final novaConta = Map<String, dynamic>.from(data['usuario'] as Map);
    final novaExpiracao = DateTime.parse(data['expiraEm'] as String);
    await storage.write(key: 'sessao_v1', value: jsonEncode(data));
    token = novoToken;
    usuario = novaConta;
    expiraEm = novaExpiracao;
    _restauro = Future<void>.value();
    notifyListeners();
  }

  Future<void> atualizarUsuario(Map<String, dynamic> conta) async {
    if (token == null || expiraEm == null) return;
    final tokenAtual = token;
    await salvar({
      'token': tokenAtual,
      'expiraEm': expiraEm!.toUtc().toIso8601String(),
      'usuario': conta,
    });
  }

  Future<void> limpar() async {
    token = null;
    usuario = null;
    expiraEm = null;
    notifyListeners();
    await storage.delete(key: 'sessao_v1');
  }
}
