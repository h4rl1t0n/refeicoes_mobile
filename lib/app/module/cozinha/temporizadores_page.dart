import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/cozinha_timers.dart';
import '../../core/sessao_service.dart';
import '../../models/cozinha/temporizador.dart';

Future<void> criarTemporizador(
  BuildContext context, {
  String titulo = 'Temporizador',
}) async {
  final form = GlobalKey<FormState>();
  String nome = titulo, minutos = '10', segundos = '0';
  bool ocupado = false;
  String? erro;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => StatefulBuilder(
      builder: (context, atualizar) => PopScope(
        canPop: !ocupado,
        child: AlertDialog(
          title: const Text('Novo temporizador'),
          content: SingleChildScrollView(
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: nome,
                    enabled: !ocupado,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nome (forno, descanso, cozimento...)',
                    ),
                    onChanged: (v) => nome = v,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: minutos,
                          enabled: !ocupado,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Minutos',
                          ),
                          onChanged: (v) => minutos = v,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 0 || n > 1440
                                ? '0 a 1440'
                                : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          initialValue: segundos,
                          enabled: !ocupado,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Segundos',
                          ),
                          onChanged: (v) => segundos = v,
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 0 || n > 59
                                ? '0 a 59'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  if (erro != null)
                    Text(
                      erro!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: ocupado ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: ocupado
                  ? null
                  : () async {
                      if (!form.currentState!.validate()) return;
                      final duracao = Duration(
                        minutes: int.parse(minutos),
                        seconds: int.parse(segundos),
                      );
                      if (duracao <= Duration.zero ||
                          duracao > const Duration(hours: 24)) {
                        atualizar(
                          () => erro =
                              'Escolha um tempo entre 1 segundo e 24 horas.',
                        );
                        return;
                      }
                      atualizar(() {
                        ocupado = true;
                        erro = null;
                      });
                      try {
                        await CozinhaTimers.instance.adicionar(nome, duracao);
                        if (context.mounted) Navigator.pop(context);
                      } catch (e) {
                        if (context.mounted) {
                          atualizar(() {
                            ocupado = false;
                            erro = e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      }
                    },
              child: Text(ocupado ? 'Iniciando...' : 'Iniciar'),
            ),
          ],
        ),
      ),
    ),
  );
}

class ListaTemporizadores extends StatelessWidget {
  const ListaTemporizadores({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: CozinhaTimers.instance,
    builder: (context, _) {
      final servico = CozinhaTimers.instance;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (servico.erro != null) Text(servico.erro!),
          if (servico.itens.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Nenhum temporizador. Adicione um para acompanhar o preparo.',
              ),
            ),
          for (final timer in servico.itens)
            Card(
              child: ListTile(
                leading: Icon(
                  timer.restante(DateTime.now()) == Duration.zero
                      ? Icons.alarm_on
                      : Icons.timer,
                ),
                title: Text(timer.titulo),
                subtitle: Text(
                  '${timer.restante(DateTime.now()) == Duration.zero ? 'Concluído' : relogioCozinha(timer.restante(DateTime.now()))}${!timer.exato ? '\nO Android pode atrasar o aviso em segundo plano. Ative alarmes exatos nas configurações do app.' : ''}',
                ),
                trailing: IconButton(
                  tooltip: 'Remover temporizador',
                  icon: const Icon(Icons.close),
                  onPressed: () async {
                    try {
                      await servico.remover(timer);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Não foi possível remover o temporizador.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
            ),
        ],
      );
    },
  );
}

class TemporizadoresPage extends StatefulWidget {
  const TemporizadoresPage({super.key});
  @override
  State<TemporizadoresPage> createState() => _TemporizadoresPageState();
}

class _TemporizadoresPageState extends State<TemporizadoresPage> {
  @override
  void initState() {
    super.initState();
    CozinhaTimers.instance.vincular(Modular.get<SessaoService>());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Temporizadores')),
    body: const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: ListaTemporizadores(),
      ),
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => criarTemporizador(context),
      icon: const Icon(Icons.add_alarm),
      label: const Text('Novo temporizador'),
    ),
  );
}
