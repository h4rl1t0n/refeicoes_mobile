import 'package:dio/io.dart';
import 'package:dio/dio.dart';

import '../../core/sessao_service.dart';

class AuthRepository {
  final DioForNative client;
  final SessaoService sessao;
  AuthRepository(this.client, this.sessao);
  Future<void> entrar({
    required String email,
    required String senha,
    String? nome,
  }) async {
    try {
      final response = await client.post(
        nome == null ? 'auth/entrar' : 'auth/cadastrar',
        data: {
          'email': email.trim(),
          'senha': senha,
          if (nome != null) 'nome': nome.trim(),
        },
      );
      await sessao.salvar(Map<String, dynamic>.from(response.data as Map));
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(
        data is Map && data['message'] is String
            ? data['message']
            : 'Não foi possível entrar. Verifique a conexão e tente novamente.',
      );
    }
  }

  Future<void> atualizarPerfil(String nome, String? fotoUrl) async {
    final tokenAtual = sessao.token;
    try {
      final resposta = await client.put(
        'auth/me',
        data: {'nome': nome.trim(), 'fotoUrl': fotoUrl},
      );
      if (tokenAtual != sessao.token) {
        throw Exception('A sessão mudou. Entre novamente.');
      }
      await sessao.atualizarUsuario(
        Map<String, dynamic>.from(resposta.data as Map),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(
        data is Map && data['message'] is String
            ? data['message']
            : 'Não foi possível atualizar seu perfil. Tente novamente.',
      );
    }
  }

  Future<void> sair() async {
    try {
      await client.post('auth/sair');
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
    }
    await sessao.limpar();
  }
}
