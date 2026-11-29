import '../../config/theme/components/avatar_usuario.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../models/chat/chat_models.dart';
import '../../repository/chat/chat_repository.dart';

class NovaConversaDialog extends StatefulWidget {
  const NovaConversaDialog({super.key});
  @override
  State<NovaConversaDialog> createState() => _NovaConversaDialogState();
}

class _NovaConversaDialogState extends State<NovaConversaDialog> {
  final repo = Modular.get<ChatRepository>();
  final busca = TextEditingController();
  Timer? _timer;
  List<ChatPessoa> pessoas = [];
  bool buscando = false, abrindo = false;
  int _versao = 0;
  String? erro;
  void pesquisar(String termo) {
    _timer?.cancel();
    final versao = ++_versao;
    setState(() {
      erro = null;
      pessoas = [];
      buscando = termo.trim().length >= 2;
    });
    if (termo.trim().length < 2) return;
    _timer = Timer(const Duration(milliseconds: 350), () async {
      try {
        final lista = await repo.pessoas(termo);
        if (mounted && versao == _versao) setState(() => pessoas = lista);
      } catch (e) {
        if (mounted && versao == _versao) setState(() => erro = e.toString());
      } finally {
        if (mounted && versao == _versao) setState(() => buscando = false);
      }
    });
  }

  Future<void> abrir(ChatPessoa pessoa) async {
    if (abrindo) return;
    setState(() {
      abrindo = true;
      erro = null;
    });
    try {
      final conversa = await repo.abrir(pessoa.id);
      if (mounted) Navigator.of(context).pop(conversa);
    } catch (e) {
      if (mounted) setState(() => erro = e.toString());
    } finally {
      if (mounted) setState(() => abrindo = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    busca.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !abrindo,
    child: AlertDialog(
      title: const Text('Nova conversa'),
      content: SizedBox(
        width: 440,
        height: MediaQuery.sizeOf(context).height * .45,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: busca,
              enabled: !abrindo,
              autofocus: true,
              maxLength: 100,
              onChanged: pesquisar,
              decoration: const InputDecoration(
                labelText: 'Buscar pelo nome',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            if (erro != null)
              Text(
                erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (abrindo || buscando) const LinearProgressIndicator(),
            Expanded(
              child: pessoas.isEmpty
                  ? Center(
                      child: Text(
                        busca.text.trim().length < 2
                            ? 'Digite pelo menos duas letras.'
                            : buscando
                            ? 'Buscando...'
                            : 'Nenhuma pessoa encontrada.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: pessoas.length,
                      itemBuilder: (context, i) => ListTile(
                        enabled: !abrindo,
                        leading: AvatarUsuario(
                          nome: pessoas[i].nome,
                          fotoUrl: pessoas[i].fotoUrl,
                        ),
                        title: Text(pessoas[i].nome),
                        subtitle: Text('Conta #${pessoas[i].id}'),
                        onTap: () => abrir(pessoas[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: abrindo ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}
