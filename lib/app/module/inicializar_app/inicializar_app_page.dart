import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app_module.dart';
import '../../core/foto_service.dart';
import '../../core/sessao_service.dart';
import '../../core/notificacoes_service.dart';
import '../../core/cozinha_timers.dart';

class InicializarAppPage extends StatefulWidget {
  const InicializarAppPage({super.key});

  @override
  State<InicializarAppPage> createState() => _InicializarAppPageState();
}

class _InicializarAppPageState extends State<InicializarAppPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 2000));
      if (!mounted) return;
      try {
        final sessao = Modular.get<SessaoService>();
        NotificacoesService.instance.vincular(sessao);
        CozinhaTimers.instance.vincular(sessao);
        await sessao.restaurar();
        if (sessao.autenticado) {
          try {
            await Modular.get<FotoService>().recuperar();
          } catch (_) {}
        }
        if (mounted) {
          Modular.to.navigate(sessao.autenticado ? routeCategoria : '/entrar/');
          unawaited(NotificacoesService.instance.pronto());
        }
      } catch (_) {
        if (mounted) Modular.to.navigate('/entrar/');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(color: Colors.transparent),
          child: Center(
            child: FadeTransition(
              opacity: _animation,
              child: Image.asset('assets/images/mae_wb.png', fit: BoxFit.cover),
            ),
          ),
        ),
      ),
    );
  }
}
