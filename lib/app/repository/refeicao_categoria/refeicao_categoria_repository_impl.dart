import '../../models/receita/item_receita.dart';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../core/dio_failure.dart';
import '../../core/exceptions/failure.dart';
import '../../models/receita/receita_model.dart';
import '../../models/receita/receita_response_dto.dart';
import 'refeicao_categoria_repository.dart';

class RefeicaoCategoriaRepositoryImpl implements RefeicaoCategoriaRepository {
  final DioForNative client;
  RefeicaoCategoriaRepositoryImpl(this.client);

  @override
  Future<Result<List<ReceitaResponseDTO>, Failure>> findAll({
    required int idCategoria,
  }) async {
    try {
      final response = await client.get('categorias/$idCategoria/receitas');

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((categoria) => ReceitaResponseDTO.fromJson(categoria))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao carregar receitas'));
    }
  }

  @override
  Future<Result<ReceitaResponseDTO, Failure>> createReceita({
    required ReceitaModel receita,
    required int idCategoria,
  }) async {
    try {
      final response = await client.post(
        'categorias/$idCategoria/receitas',
        data: receita.toJson(),
      );

      if (response.statusCode == 201) {
        final result = ReceitaResponseDTO.fromJson(response.data);
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar uma receita'));
    }
  }

  @override
  Future<Result<bool, Failure>> deleteRefeicao({
    required int idRefeicao,
  }) async {
    try {
      final response = await client.delete('receitas/$idRefeicao');

      if (response.statusCode == 204) {
        return Success(true);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao carregar receitas'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> findAllIngredientes({
    required int idRefeicao,
  }) async {
    try {
      final response = await client.get('receitas/$idRefeicao/ingredientes');

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao carregar receitas'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> findAllPassos({
    required int idRefeicao,
  }) async {
    try {
      final response = await client.get('receitas/$idRefeicao/passos');

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao carregar receitas'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> createIngredientesReceita({
    required int idRefeicao,
    required String item,
  }) async {
    try {
      final response = await client.post(
        'receitas/$idRefeicao/ingredientes',
        data: {'item': item},
      );

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar ingrediante'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> createPassosReceita({
    required int idRefeicao,
    required String item,
  }) async {
    try {
      final response = await client.post(
        'receitas/$idRefeicao/passos',
        data: {'item': item},
      );

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar passo'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> deleteIngredientesReceita({
    required int idRefeicao,
    required int idItem,
  }) async {
    try {
      final response = await client.delete(
        'receitas/$idRefeicao/ingredientes/$idItem',
      );

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar passo'));
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> deletePassosReceita({
    required int idRefeicao,
    required int idItem,
  }) async {
    try {
      final response = await client.delete(
        'receitas/$idRefeicao/passos/$idItem',
      );

      if (response.statusCode == 200) {
        final result = (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList();
        return Success(result);
      }

      return Error(DioFailure(message: response.data['message'] as String));
    } on DioException catch (_) {
      return Error(DioFailure(message: 'Erro ao adicionar passo'));
    }
  }

  String _mensagemErro(DioException error, String fallback) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (data is String && data.isNotEmpty && data.length < 300) return data;
    return fallback;
  }

  @override
  Future<Result<ReceitaResponseDTO, Failure>> updateReceita({
    required int idRefeicao,
    required ReceitaModel receita,
  }) async {
    try {
      final response = await client.put(
        'receitas/$idRefeicao',
        data: receita.toJson(),
      );
      return Success(
        ReceitaResponseDTO.fromJson(response.data as Map<String, dynamic>),
      );
    } on DioException catch (error) {
      return Error(
        DioFailure(
          message: _mensagemErro(error, 'Não foi possível salvar a receita.'),
        ),
      );
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> salvarItem({
    required int idRefeicao,
    required bool ingrediente,
    int? idItem,
    required ItemEdicao dados,
  }) async {
    final caminho =
        'receitas/$idRefeicao/${ingrediente ? 'ingredientes' : 'passos'}';
    try {
      final response = idItem == null
          ? await client.post(caminho, data: dados.toJson())
          : await client.put('$caminho/$idItem', data: dados.toJson());
      return Success(
        (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      return Error(
        DioFailure(
          message: _mensagemErro(error, 'Não foi possível salvar o item.'),
        ),
      );
    }
  }

  @override
  Future<Result<List<ItemReceita>, Failure>> reordenarPassos({
    required int idRefeicao,
    required List<int> ids,
  }) async {
    try {
      final response = await client.put(
        'receitas/$idRefeicao/passos/ordem',
        data: {'ids': ids},
      );
      return Success(
        (response.data as List)
            .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (error) {
      return Error(
        DioFailure(
          message: _mensagemErro(
            error,
            'Não foi possível salvar a ordem dos passos.',
          ),
        ),
      );
    }
  }
}
