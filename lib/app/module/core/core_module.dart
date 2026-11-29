import 'package:dio/io.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/custom_dio.dart';
import '../../core/sessao_service.dart';
import '../../core/chat_realtime.dart';
import '../../repository/chat/chat_repository.dart';
import '../../core/foto_service.dart';
import '../../repository/auth/auth_repository.dart';
import '../../repository/organizacao/organizacao_repository.dart';

class CoreModule extends Module {
  @override
  void exportedBinds(Injector i) {
    i.addSingleton<SessaoService>(() => SessaoService());
    i.addSingleton<DioForNative>(CustomDio.new);
    i.addSingleton<AuthRepository>(AuthRepository.new);
    i.addSingleton<FotoService>(FotoService.new);
    i.addSingleton<OrganizacaoRepository>(OrganizacaoRepository.new);
    i.addSingleton<ChatRepository>(ChatRepository.new);
    i.addSingleton<ChatRealtime>(ChatRealtime.new);
    super.exportedBinds(i);
  }
}
