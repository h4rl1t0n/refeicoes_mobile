import 'package:flutter_modular/flutter_modular.dart';

import 'module/categoria/categoria_module.dart';
import 'module/chat/conversas_page.dart';
import 'module/chat/conversa_page.dart';
import 'module/chat/chat_args.dart';
import 'models/receita/receita_response_dto.dart';
import 'core/conta_guard.dart';
import 'module/conta/notificacoes_page.dart';
import 'module/conta/entrar_page.dart';
import 'module/conta/conta_page.dart';
import 'module/conta/editar_perfil_page.dart';
import 'module/conta/aparencia_page.dart';
import 'module/conta/sobre_page.dart';
import 'module/organizacao/favoritos_page.dart';
import 'module/organizacao/lista_compras_page.dart';
import 'module/organizacao/cardapio_page.dart';
import 'module/cozinha/preparo_guiado_page.dart';
import 'module/cozinha/temporizadores_page.dart';
import 'module/core/core_module.dart';
import 'module/inicializar_app/inicializar_app_module.dart';
import 'module/receitas_refeicoes/receitas_refeicoes_module.dart';
import 'module/refeicoes_categoria/refeicoes_categoria_module.dart';

class AppModule extends Module {
  @override
  List<Module> get imports => [CoreModule()];

  @override
  void routes(r) {
    r.module(Modular.initialRoute, module: InicializarAppModule());
    r.child('/entrar/', child: (_) => const EntrarPage());
    r.child(
      '/perfil/',
      child: (_) => const EditarPerfilPage(),
      guards: [ContaGuard()],
    );
    r.child(
      '/aparencia/',
      child: (_) => const AparenciaPage(),
      guards: [ContaGuard()],
    );
    r.child(
      '/notificacoes/',
      child: (_) => const NotificacoesPage(),
      guards: [ContaGuard()],
    );
    r.child('/sobre/', child: (_) => const SobrePage());
    r.child(
      '/cardapio/',
      child: (_) => const CardapioPage(),
      guards: [ContaGuard()],
    );
    r.child(
      '/temporizadores/',
      child: (_) => const TemporizadoresPage(),
      guards: [ContaGuard()],
    );
    r.child(
      '/preparo/',
      child: (_) =>
          PreparoGuiadoPage(receita: r.args.data as ReceitaResponseDTO),
      guards: [ContaGuard()],
    );
    r.child(
      '/conversas/',
      child: (_) =>
          ConversasPage(compartilhar: r.args.data as ReceitaResponseDTO?),
      guards: [ContaGuard()],
    );
    r.child(
      '/chat/',
      child: (_) => ConversaPage(args: r.args.data as ChatArgs),
      guards: [ContaGuard()],
    );
    r.child('/conta/', child: (_) => const ContaPage(), guards: [ContaGuard()]);
    r.module(routeCategoria, module: CategoriaModule(), guards: [ContaGuard()]);
    r.child(
      routeFavoritos,
      child: (_) => const FavoritosPage(),
      guards: [ContaGuard()],
    );
    r.child(
      routeListaCompras,
      child: (_) => const ListaComprasPage(),
      guards: [ContaGuard()],
    );
    r.module(
      routeRefeicaoCategoria,
      module: RefeicoesCategoriaModule(),
      guards: [ContaGuard()],
    );
    r.module(
      routeReceitaRefeicao,
      module: ReceitasRefeicoesModule(),
      guards: [ContaGuard()],
    );
  }
}

const routeCategoria = '/categoria/';
const routeRefeicaoCategoria = '/refeicao-categoria/';
const routeReceitaRefeicao = '/receita-refeicao/';

const routeFavoritos = '/favoritos/';
const routeListaCompras = '/lista-compras/';
