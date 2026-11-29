import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../repository/chat/chat_repository.dart';

class FotoChat extends StatefulWidget {
  final int conversaId, mensagemId;
  const FotoChat({super.key, required this.conversaId, required this.mensagemId});
  @override
  State<FotoChat> createState() => _FotoChatState();
}

class _FotoChatState extends State<FotoChat> {
  late Future<Uint8List> dados;
  @override
  void initState() {
    super.initState();
    dados = carregar();
  }

  Future<Uint8List> carregar() => Modular.get<ChatRepository>().foto(widget.conversaId, widget.mensagemId);
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    width: 280,
    child: FutureBuilder<Uint8List>(
      future: dados,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return TextButton.icon(
            onPressed: () => setState(() => dados = carregar()),
            icon: const Icon(Icons.refresh),
            label: const Text('Carregar foto'),
          );
        }
        final bytes = snapshot.data;
        if (bytes == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return InkWell(
          onTap: () {
            showDialog<void>(
              context: context,
              builder: (context) {
                return Dialog.fullscreen(
                  child: Scaffold(
                    appBar: AppBar(
                      title: const Text('Foto'),
                      leading: CloseButton(onPressed: () => Navigator.pop(context)),
                    ),
                    body: Center(child: InteractiveViewer(minScale: .5, maxScale: 5, child: Image.memory(bytes))),
                  ),
                );
              },
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(bytes, fit: BoxFit.cover, cacheWidth: 640),
          ),
        );
      },
    ),
  );
}
