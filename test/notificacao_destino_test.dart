import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:refeicoes/app/core/notificacao_destino.dart';
import 'package:refeicoes/firebase_options.dart';

void main() {
  test('configuração Dart corresponde ao aplicativo Android cadastrado', () {
    final json = jsonDecode(
      File('android/app/google-services.json').readAsStringSync(),
    ) as Map;
    final cliente = (json['client'] as List).singleWhere(
      (c) =>
          c['client_info']['android_client_info']['package_name'] ==
          'com.example.refeicoes',
    );
    final options = DefaultFirebaseOptions.android;
    expect(options.appId, cliente['client_info']['mobilesdk_app_id']);
    expect(options.projectId, json['project_info']['project_id']);
    expect(options.messagingSenderId, json['project_info']['project_number']);
    expect(options.apiKey == cliente['api_key'][0]['current_key'], isTrue);
  });

  test('aceita somente IDs positivos de conversa', () {
    expect(NotificacaoDestino.conversa({'conversaId': '12'}), 12);
    expect(NotificacaoDestino.conversa({'conversaId': 12}), 12);
    for (final valor in [null, '', 'abc', '1.5', '0', '-3', [], {}]) {
      expect(NotificacaoDestino.conversa({'conversaId': valor}), isNull);
    }
  });

  test('ignora o destinatário de outra conta e exige usuário conectado', () {
    expect(NotificacaoDestino.pertenceA({'usuarioId': '2'}, 2), isTrue);
    expect(NotificacaoDestino.pertenceA({'usuarioId': '2'}, 3), isFalse);
    expect(NotificacaoDestino.pertenceA({'usuarioId': '2'}, null), isFalse);
    expect(NotificacaoDestino.pertenceA({}, null), isFalse);
    expect(NotificacaoDestino.pertenceA({}, 2), isTrue);
  });
}
