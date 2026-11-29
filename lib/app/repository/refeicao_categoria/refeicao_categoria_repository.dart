import '../../models/receita/item_receita.dart';

import 'package:multiple_result/multiple_result.dart';

import '../../core/exceptions/failure.dart';
import '../../models/receita/receita_model.dart';
import '../../models/receita/receita_response_dto.dart';

abstract class RefeicaoCategoriaRepository {
  Future<Result<List<ReceitaResponseDTO>, Failure>> findAll({
    required int idCategoria,
  });
  Future<Result<ReceitaResponseDTO, Failure>> createReceita({
    required ReceitaModel receita,
    required int idCategoria,
  });
  Future<Result<bool, Failure>> deleteRefeicao({required int idRefeicao});

  Future<Result<List<ItemReceita>, Failure>> findAllIngredientes({
    required int idRefeicao,
  });
  Future<Result<List<ItemReceita>, Failure>> findAllPassos({
    required int idRefeicao,
  });

  Future<Result<List<ItemReceita>, Failure>> createIngredientesReceita({
    required int idRefeicao,
    required String item,
  });
  Future<Result<List<ItemReceita>, Failure>> createPassosReceita({
    required int idRefeicao,
    required String item,
  });

  Future<Result<List<ItemReceita>, Failure>> deleteIngredientesReceita({
    required int idRefeicao,
    required int idItem,
  });
  Future<Result<List<ItemReceita>, Failure>> deletePassosReceita({
    required int idRefeicao,
    required int idItem,
  });
  Future<Result<ReceitaResponseDTO, Failure>> updateReceita({
    required int idRefeicao,
    required ReceitaModel receita,
  });
  Future<Result<List<ItemReceita>, Failure>> salvarItem({
    required int idRefeicao,
    required bool ingrediente,
    int? idItem,
    required ItemEdicao dados,
  });
  Future<Result<List<ItemReceita>, Failure>> reordenarPassos({
    required int idRefeicao,
    required List<int> ids,
  });
}
