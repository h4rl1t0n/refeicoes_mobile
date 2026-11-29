import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app_module.dart';
import '../../config/theme/components/imagem_remota.dart';
import '../../config/theme/components/botao_favorito.dart';
import '../../models/receita/receita_response_dto.dart';
import '../../repository/organizacao/organizacao_repository.dart';

class FavoritosPage extends StatefulWidget {
  const FavoritosPage({super.key});
  @override
  State<FavoritosPage> createState() => _FavoritosPageState();
}

class _FavoritosPageState extends State<FavoritosPage> {
  List<ReceitaResponseDTO> receitas = [];
  bool carregando = true;
  String? erro;
  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() {
      carregando = true;
      erro = null;
    });
    try {
      final dados = await Modular.get<OrganizacaoRepository>().favoritas();
      if (mounted) setState(() => receitas = dados);
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Favoritos'),
      actions: [
        IconButton(
          tooltip: 'Lista de compras',
          onPressed: () => Modular.to.pushNamed(routeListaCompras),
          icon: const Icon(Icons.shopping_cart),
        ),
      ],
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: carregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Suas receitas de sempre.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            if (carregando)
              const Center(child: CircularProgressIndicator())
            else if (erro != null)
              Column(
                children: [
                  Text(erro!),
                  TextButton(
                    onPressed: carregar,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              )
            else if (receitas.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(Icons.favorite, size: 44),
                      SizedBox(height: 16),
                      Text(
                        'Toque no coração de uma receita para encontrá-la aqui.',
                      ),
                    ],
                  ),
                ),
              ),
            if (!carregando && erro == null)
              for (final receita in receitas)
                Card(
                  key: ValueKey(receita.id),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: ImagemRemota(url: receita.imagemUrl),
                      ),
                    ),
                    title: Text(receita.titulo ?? 'Receita'),
                    subtitle: Text(
                      '${receita.tempoPreparo ?? 0} min · ${receita.porcoes} porções',
                    ),
                    trailing: BotaoFavorito(
                      receita: receita,
                      onAlterado: carregar,
                    ),
                    onTap: () async {
                      await Modular.to.pushNamed(
                        routeReceitaRefeicao,
                        arguments: receita,
                      );
                      if (mounted) await carregar();
                    },
                  ),
                ),
          ],
        ),
      ),
    ),
  );
}
