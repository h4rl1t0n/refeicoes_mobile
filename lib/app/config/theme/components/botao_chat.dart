import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../core/chat_realtime.dart';

class BotaoChat extends StatelessWidget {
  const BotaoChat({super.key});
  @override
  Widget build(BuildContext context) {
    final chat = Modular.get<ChatRealtime>();
    chat.iniciar();
    return ListenableBuilder(
      listenable: chat,
      builder: (context, _) => IconButton(
        tooltip: chat.naoLidas > 0
            ? 'Conversas: ${chat.naoLidas} mensagens não lidas'
            : 'Conversas',
        onPressed: () => Modular.to.pushNamed('/conversas/'),
        icon: Badge(
          isLabelVisible: chat.naoLidas > 0,
          label: Text(chat.naoLidas > 99 ? '99+' : '${chat.naoLidas}'),
          child: const Icon(Icons.chat),
        ),
      ),
    );
  }
}
