import 'package:flutter_modular/flutter_modular.dart';

import 'sessao_service.dart';

class ContaGuard extends RouteGuard {
  ContaGuard() : super(redirectTo: '/entrar/');
  @override
  Future<bool> canActivate(String path, ParallelRoute route) async {
    final sessao = Modular.get<SessaoService>();
    try {
      await sessao.restaurar();
      return sessao.autenticado;
    } catch (_) {
      return false;
    }
  }
}
