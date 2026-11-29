import 'package:dio/dio.dart';

import '../../core/env.dart';

class DispositivoPushRepository {
  final Dio client;
  DispositivoPushRepository({Dio? client})
    : client =
          client ??
          Dio(
            BaseOptions(
              baseUrl: Env.apiURL,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
              sendTimeout: const Duration(seconds: 8),
              followRedirects: false,
            ),
          );

  // Usa a sessão capturada no início da operação. Uma troca de conta não pode
  // substituir o Authorization de uma requisição que já estava na fila.
  Options _opcoes(String sessao) =>
      Options(headers: {'Authorization': 'Bearer $sessao'});

  Future<void> registrar(String sessao, String token) async {
    await client.put(
      'notificacoes/dispositivo',
      data: {'token': token, 'tipoAlvo': 'FID'},
      options: _opcoes(sessao),
    );
  }

  Future<void> remover(String sessao) async {
    await client.delete('notificacoes/dispositivo', options: _opcoes(sessao));
  }
}
