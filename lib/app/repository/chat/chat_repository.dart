import 'package:dio/dio.dart';

import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:dio/io.dart';

import '../../models/chat/chat_models.dart';
import '../../models/receita/receita_response_dto.dart';

class ChatException implements Exception {
  final String mensagem;
  const ChatException(this.mensagem);
  @override
  String toString() => mensagem;
}

class ChatRepository {
  final DioForNative client;
  ChatRepository(this.client);
  Future<T> _pedir<T>(
    Future<Response<dynamic>> Function() pedido,
    T Function(dynamic) parse,
  ) async {
    try {
      return parse((await pedido()).data);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ChatException(
        data is Map && data['message'] is String ? data['message'] as String : 'Não foi possível concluir. Verifique a conexão e tente novamente.',
      );
    }
  }

  Map<String, dynamic> _map(dynamic j) => Map<String, dynamic>.from(j as Map);
  Future<List<ChatPessoa>> pessoas(String busca) => _pedir(
    () => client.get('chat/pessoas', queryParameters: {'busca': busca.trim()}),
    (j) => (j as List).map((v) => ChatPessoa.fromJson(_map(v))).toList(),
  );
  Future<List<ChatConversa>> conversas({int pagina = 0}) => _pedir(
    () => client.get('chat/conversas', queryParameters: {'pagina': pagina}),
    (j) => (j as List).map((v) => ChatConversa.fromJson(_map(v))).toList(),
  );
  Future<ChatConversa> abrir(int usuarioId) => _pedir(
    () => client.post('chat/conversas', data: {'usuarioId': usuarioId}),
    (j) => ChatConversa.fromJson(_map(j)),
  );
  Future<ChatConversa> conversa(int id) => _pedir(
    () => client.get('chat/conversas/$id'),
    (j) => ChatConversa.fromJson(_map(j)),
  );
  Future<List<ChatMensagem>> mensagens(int id, {int? antes}) => _pedir(
    () => client.get(
      'chat/conversas/$id/mensagens',
      queryParameters: {'antes': ?antes},
    ),
    (j) => (j as List).map((v) => ChatMensagem.fromJson(_map(v))).toList(),
  );
  Future<ChatMensagem> enviar(
    int id, {
    required String clienteId,
    String? texto,
    int? receitaId,
    int? respostaId,
  }) => _pedir(
    () => client.post(
      'chat/conversas/$id/mensagens',
      data: {
        'clienteId': clienteId,
        'texto': texto,
        'receitaId': receitaId,
        'respostaId': respostaId,
      },
    ),
    (j) => ChatMensagem.fromJson(_map(j)),
  );
  Future<ChatConversa> ler(int id, int ultima) => _pedir(
    () => client.put(
      'chat/conversas/$id/leitura',
      data: {'ultimaMensagemId': ultima},
    ),
    (j) => ChatConversa.fromJson(_map(j)),
  );
  Future<ChatConversa> silenciar(int id, bool valor) => _pedir(
    () => client.put(
      'chat/conversas/$id/preferencias',
      data: {'silenciada': valor},
    ),
    (j) => ChatConversa.fromJson(_map(j)),
  );
  Future<ChatMensagem> enviarFoto(
    int id, {
    required String clienteId,
    required XFile foto,
    String? texto,
    int? respostaId,
  }) async {
    if (await foto.length() > 8 * 1024 * 1024) {
      throw const ChatException('Escolha uma foto de até 8 MB.');
    }
    final data = FormData.fromMap({
      'clienteId': clienteId,
      'texto': texto ?? '',
      'respostaId': ?respostaId,
      'arquivo': await MultipartFile.fromFile(foto.path, filename: foto.name),
    });
    return _pedir(
      () => client.post('chat/conversas/$id/fotos', data: data),
      (j) => ChatMensagem.fromJson(_map(j)),
    );
  }

  Future<Uint8List> foto(int conversa, int mensagem) => _pedir(
    () => client.get(
      'chat/conversas/$conversa/mensagens/$mensagem/foto',
      options: Options(responseType: ResponseType.bytes),
    ),
    (j) => Uint8List.fromList((j as List).cast<int>()),
  );
  Future<int> total() => _pedir(
    () => client.get('chat/nao-lidas'),
    (j) => (j['naoLidas'] as num).toInt(),
  );
  Future<ReceitaResponseDTO> receita(int id) => _pedir(
    () => client.get('receitas/$id'),
    (j) => ReceitaResponseDTO.fromJson(_map(j)),
  );
}
