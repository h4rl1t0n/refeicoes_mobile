import 'package:flutter/material.dart';

import 'app_paleta.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeController extends ChangeNotifier {
  ThemeController._();
  static final instance = ThemeController._();
  final _storage = const FlutterSecureStorage();
  ThemeMode mode = ThemeMode.system;
  AppPaleta paleta = AppPaleta.verde;
  bool salvando = false;
  String get descricao => switch (mode) {
    ThemeMode.light => 'Claro',
    ThemeMode.dark => 'Escuro',
    ThemeMode.system => 'Tema do sistema',
  };
  Future<void> carregar() async {
    try {
      final valor = await _storage.read(key: 'tema_app');
      mode = ThemeMode.values.firstWhere(
        (tema) => tema.name == valor,
        orElse: () => ThemeMode.system,
      );
      final cor = await _storage.read(key: 'paleta_app');
      paleta = AppPaleta.values.firstWhere(
        (p) => p.name == cor,
        orElse: () => AppPaleta.verde,
      );
    } catch (_) {
      mode = ThemeMode.system;
    }
  }

  Future<void> definir(ThemeMode valor) async {
    if (salvando || valor == mode) return;
    final anterior = mode;
    mode = valor;
    salvando = true;
    notifyListeners();
    try {
      await _storage.write(key: 'tema_app', value: valor.name);
    } catch (_) {
      mode = anterior;
      rethrow;
    } finally {
      salvando = false;
      notifyListeners();
    }
  }

  Future<void> definirPaleta(AppPaleta valor) async {
    if (salvando || valor == paleta) return;
    final anterior = paleta;
    paleta = valor;
    salvando = true;
    notifyListeners();
    try {
      await _storage.write(key: 'paleta_app', value: valor.name);
    } catch (_) {
      paleta = anterior;
      rethrow;
    } finally {
      salvando = false;
      notifyListeners();
    }
  }
}
