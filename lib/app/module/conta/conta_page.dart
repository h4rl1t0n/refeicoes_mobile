import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/sessao_service.dart';
import '../../config/theme/components/botao_tema.dart';
import '../../config/theme/theme_controller.dart';
import '../../repository/auth/auth_repository.dart';

class ContaPage extends StatefulWidget {
  const ContaPage({super.key});
  @override
  State<ContaPage> createState() => _ContaPageState();
}

class _ContaPageState extends State<ContaPage> {
  bool saindo = false;
  Future<void> sair() async {
    setState(() => saindo = true);
    try {
      await Modular.get<AuthRepository>().sair();
      if (mounted) Modular.to.navigate('/entrar/');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível encerrar a sessão. Verifique a conexão e tente novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saindo = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = Modular.get<SessaoService>().usuario;
    return Scaffold(
      appBar: AppBar(title: const Text('Minha conta')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.account_circle, size: 72),
            const SizedBox(height: 16),
            Text(
              usuario?['nome'] as String? ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              usuario?['email'] as String? ?? '',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const Text(
              'Favoritos e lista de compras são exclusivos desta conta. As receitas fazem parte do catálogo compartilhado.',
            ),
            const SizedBox(height: 24),
            Card(
              child: ListenableBuilder(
                listenable: ThemeController.instance,
                builder: (context, _) => ListTile(
                  leading: const Icon(Icons.palette),
                  title: const Text('Aparência'),
                  subtitle: Text(ThemeController.instance.descricao),
                  trailing: const BotaoTema(),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: saindo ? null : sair,
              icon: const Icon(Icons.logout),
              label: Text(saindo ? 'Saindo...' : 'Sair da conta'),
            ),
          ],
        ),
      ),
    );
  }
}
