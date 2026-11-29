import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/notificacoes_service.dart';

class NotificacoesPage extends StatefulWidget {
  const NotificacoesPage({super.key});
  @override
  State<NotificacoesPage> createState() => _NotificacoesPageState();
}

class _NotificacoesPageState extends State<NotificacoesPage> {
  final servico = NotificacoesService.instance;
  bool carregando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => atualizar());
  }

  Future<void> atualizar({bool solicitar = false}) async {
    if (carregando || !mounted) return;
    setState(() => carregando = true);
    await servico.atualizar(solicitar: solicitar);
    if (mounted) setState(() => carregando = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notificações')),
    body: ListenableBuilder(
      listenable: servico,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Icon(Icons.notifications, size: 56),
          const SizedBox(height: 24),
          Text(
            servico.registrado
                ? 'Dispositivo registrado para receber mensagens do chat.'
                : 'Dispositivo ainda não registrado para notificações do chat.',
          ),
          const SizedBox(height: 24),
          Text(
            servico.permissao == AuthorizationStatus.authorized
                ? 'Notificações permitidas'
                : 'Permita receber notificações',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          const Text(
            'Receba avisos de novas mensagens e receitas compartilhadas. '
            'Você pode alterar a permissão nas configurações do Android.',
          ),
          const SizedBox(height: 16),
          if (servico.erro != null)
            Text(
              servico.erro!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          FilledButton.icon(
            onPressed: carregando ? null : () => atualizar(solicitar: true),
            icon: const Icon(Icons.notifications_active),
            label: Text(carregando ? 'Verificando...' : 'Verificar permissão'),
          ),
          const SizedBox(height: 24),
          const Text('Teste neste dispositivo'),
          const SizedBox(height: 8),
          const Text(
            'Copie o identificador de instalação (FID) para enviar uma mensagem de teste pelo console do Firebase. '
            'As mensagens do chat geram avisos quando o envio está habilitado no servidor.',
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: servico.token == null
                ? null
                : () async {
                    await Clipboard.setData(
                      ClipboardData(text: servico.token!),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Identificador copiado.')),
                      );
                    }
                  },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar identificador de teste'),
          ),
          TextButton(
            onPressed: carregando ? null : atualizar,
            child: const Text('Atualizar registro'),
          ),
        ],
      ),
    ),
  );
}
