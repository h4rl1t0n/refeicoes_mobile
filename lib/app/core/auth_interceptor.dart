import 'package:dio/dio.dart';
import 'package:flutter_modular/flutter_modular.dart';

import 'sessao_service.dart';

class AuthInterceptor extends Interceptor {
  final SessaoService sessao;
  AuthInterceptor(this.sessao);
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final base = Uri.parse(options.baseUrl);
    if (sessao.token != null && options.uri.origin == base.origin) {
      options.headers['Authorization'] = 'Bearer ${sessao.token}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final usado = err.requestOptions.headers['Authorization'];
    if (err.response?.statusCode == 401 &&
        usado != null &&
        usado == 'Bearer ${sessao.token}' &&
        !err.requestOptions.path.startsWith('auth/')) {
      try {
        await sessao.limpar();
      } catch (_) {}
      Modular.to.navigate('/entrar/');
    }
    handler.next(err);
  }
}
