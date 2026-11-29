import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:image_picker/image_picker.dart';

import 'sessao_service.dart';

class FotoService {
  final DioForNative client;
  final SessaoService sessao;
  final ImagePicker picker = ImagePicker();
  XFile? recuperada;
  int? donoRecuperada;
  FotoService(this.client, this.sessao) {
    sessao.addListener(() {
      if (sessao.usuario?['id'] != donoRecuperada) recuperada = null;
    });
  }
  Future<void> recuperar() async {
    if (!Platform.isAndroid || !sessao.autenticado) return;
    final resposta = await picker.retrieveLostData();
    if (resposta.files?.isNotEmpty ?? false) {
      recuperada = resposta.files!.first;
      donoRecuperada = sessao.usuario?['id'] as int?;
    }
  }

  Future<String?> escolher(ImageSource origem) async {
    final foto = await picker.pickImage(
      source: origem,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return foto == null ? null : enviar(foto);
  }

  Future<String> enviar(XFile foto) async {
    if (await foto.length() > 8 * 1024 * 1024) {
      throw Exception('Escolha uma imagem de até 8 MB.');
    }
    try {
      final response = await client.post(
        'imagens',
        data: FormData.fromMap({
          'arquivo': await MultipartFile.fromFile(
            foto.path,
            filename: foto.name,
          ),
        }),
      );
      return (response.data as Map)['url'] as String;
    } on DioException catch (e) {
      final data = e.response?.data;
      throw Exception(
        data is Map && data['message'] is String ? data['message'] : 'Não foi possível enviar a foto. Verifique a conexão e tente novamente.',
      );
    }
  }
}
