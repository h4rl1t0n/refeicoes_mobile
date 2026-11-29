import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import 'auth_interceptor.dart';
import 'env.dart';
import 'sessao_service.dart';

class CustomDio extends DioForNative {
  CustomDio(SessaoService sessao)
    : super(
        BaseOptions(
          baseUrl: Env.apiURL,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 90),
          sendTimeout: const Duration(seconds: 90),
          receiveDataWhenStatusError: true,
          followRedirects: false,
        ),
      ) {
    interceptors.add(AuthInterceptor(sessao));
  }
}
