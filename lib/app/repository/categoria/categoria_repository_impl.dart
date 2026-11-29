import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../core/dio_failure.dart';
import '../../core/exceptions/failure.dart';
import '../../models/categoria/categoria_model.dart';
import '../../models/categoria/categoria_response_dto.dart';
import 'categoria_repository.dart';

class CategoriaRepositoryImpl implements CategoriaRepository {
  final DioForNative client;

  CategoriaRepositoryImpl(this.client);

  @override
  Future<Result<List<CategoriaResponseDTO>, Failure>> findAll() async {
    try {
      final response = await client.get('categorias');

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((categoria) => CategoriaResponseDTO.fromJson(categoria))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao carregar categorias'));
    }
  }

  @override
  Future<Result<CategoriaResponseDTO, Failure>> createCategoria({
    required CategoriaModel categoria,
  }) async {
    try {
      final response = await client.post(
        'categorias',
        data: categoria.toJson(),
      );

      if (response.statusCode == 201) {
        final result = CategoriaResponseDTO.fromJson(response.data);
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar categoria'));
    }
  }

  @override
  Future<Result<CategoriaResponseDTO, Failure>> updateCategoria({
    required int idCategoria,
    required CategoriaModel categoria,
  }) async {
    try {
      final response = await client.put(
        'categorias/$idCategoria',
        data: categoria.toJson(),
      );
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return Success(CategoriaResponseDTO.fromJson(response.data));
      }
      return Error(
        DioFailure(message: 'Não foi possível atualizar a categoria'),
      );
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      return Error(
        DioFailure(
          message: status == 404
              ? 'Categoria não encontrada. Atualize a lista e tente novamente.'
              : status == 405 || status == 501
              ? 'A API ainda não oferece edição de categorias.'
              : 'Não foi possível atualizar a categoria. Tente novamente.',
        ),
      );
    }
  }

  @override
  Future<Result<bool, Failure>> deleteCategoriaById({
    required int idCategoria,
  }) async {
    try {
      final response = await client.delete('categorias/$idCategoria');

      if (response.statusCode == 204) {
        return Success(true);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(
        DioFailure(message: 'Erro ao remover categoria: $idCategoria'),
      );
    }
  }
}
