import '../../models/receita/item_receita.dart';

import 'package:mobx/mobx.dart';

import '../../core/api_handler.dart';
import '../../core/page_status.dart';
import '../../repository/refeicao_categoria/refeicao_categoria_repository.dart';

part 'receitas_refeicoes_controller.g.dart';

class ReceitasRefeicoesController = ReceitasRefeicoesControllerBase
    with _$ReceitasRefeicoesController;

abstract class ReceitasRefeicoesControllerBase with Store {
  final RefeicaoCategoriaRepository receitaRepository;

  int? idRefeicao;

  String? item;
  int? idItem;

  @readonly
  var _listIngredientes = ObservableList<ItemReceita>();

  @readonly
  var _listPassos = ObservableList<ItemReceita>();

  @readonly
  var _status = PageStatus.initial;

  @readonly
  String? _successMessage;

  @readonly
  String? _errorMessage;

  ReceitasRefeicoesControllerBase(this.receitaRepository);

  @action
  Future<void> carregarPassosReceitas() async {
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.findAllPassos(idRefeicao: idRefeicao ?? 0),
      onSuccess: (result) async {
        _listPassos.clear();
        _listPassos.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> carregarIngredientesReceitas() async {
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.findAllIngredientes(idRefeicao: idRefeicao ?? 0),
      onSuccess: (result) async {
        _listIngredientes.clear();
        _listIngredientes.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> deletarPassosReceitas() async {
    if (idItem == null) return;
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.deletePassosReceita(
        idRefeicao: idRefeicao ?? 0,
        idItem: idItem!,
      ),
      onSuccess: (result) async {
        _listPassos.clear();
        _listPassos.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> deletarIngredientesReceitas() async {
    if (idItem == null) return;
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.deleteIngredientesReceita(
        idRefeicao: idRefeicao ?? 0,
        idItem: idItem!,
      ),
      onSuccess: (result) async {
        _listIngredientes.clear();
        _listIngredientes.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> adicionarIngrediente() async {
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.createIngredientesReceita(
        idRefeicao: idRefeicao ?? 0,
        item: item ?? '-',
      ),
      onSuccess: (result) async {
        _listIngredientes.clear();
        _listIngredientes.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> adicionarPasso() async {
    _errorMessage = null;
    _successMessage = null;
    _status = PageStatus.loading;

    await handleApiCall(
      receitaRepository.createPassosReceita(
        idRefeicao: idRefeicao ?? 0,
        item: item ?? '-',
      ),
      onSuccess: (result) async {
        _listPassos.clear();
        _listPassos.addAll(result);
        _status = PageStatus.loaded;
      },
      onError: (message) {
        _errorMessage = message;
        _status = PageStatus.error;
      },
    );
  }

  @action
  Future<void> carregarTodosOsDados() async {
    if (_salvando || _status == PageStatus.loading) return;
    if (idRefeicao == null) return;
    _errorMessage = null;
    _status = PageStatus.loading;
    _listIngredientes.clear();
    _listPassos.clear();
    final erros = <String>[];
    await Future.wait([
      handleApiCall(
        receitaRepository.findAllIngredientes(idRefeicao: idRefeicao!),
        onSuccess: (result) =>
            runInAction(() => _listIngredientes.addAll(result)),
        onError: erros.add,
      ),
      handleApiCall(
        receitaRepository.findAllPassos(idRefeicao: idRefeicao!),
        onSuccess: (result) => runInAction(() => _listPassos.addAll(result)),
        onError: erros.add,
      ),
    ]);
    runInAction(() {
      _errorMessage = erros.isEmpty ? null : erros.join('\n');
      _status = erros.isEmpty ? PageStatus.loaded : PageStatus.error;
    });
  }

  @readonly
  bool _salvando = false;

  Future<String?> salvarItem({
    required bool ingrediente,
    required ItemEdicao dados,
    int? id,
  }) async {
    if (_salvando) return 'Aguarde a operação atual terminar.';
    if (idRefeicao == null) return 'Receita não identificada.';
    runInAction(() => _salvando = true);
    String? erro;
    try {
      await handleApiCall(
        receitaRepository.salvarItem(
          idRefeicao: idRefeicao!,
          ingrediente: ingrediente,
          idItem: id,
          dados: dados,
        ),
        onSuccess: (result) => runInAction(() {
          final lista = ingrediente ? _listIngredientes : _listPassos;
          lista
            ..clear()
            ..addAll(result);
        }),
        onError: (message) => erro = message,
      );
      return erro;
    } finally {
      runInAction(() => _salvando = false);
    }
  }

  Future<String?> removerItem({
    required bool ingrediente,
    required int id,
  }) async {
    if (_salvando) return 'Aguarde a operação atual terminar.';
    if (idRefeicao == null) return 'Receita não identificada.';
    runInAction(() => _salvando = true);
    String? erro;
    try {
      await handleApiCall(
        ingrediente
            ? receitaRepository.deleteIngredientesReceita(
                idRefeicao: idRefeicao!,
                idItem: id,
              )
            : receitaRepository.deletePassosReceita(
                idRefeicao: idRefeicao!,
                idItem: id,
              ),
        onSuccess: (result) => runInAction(() {
          final lista = ingrediente ? _listIngredientes : _listPassos;
          lista
            ..clear()
            ..addAll(result);
        }),
        onError: (message) => erro = message,
      );
      return erro;
    } finally {
      runInAction(() => _salvando = false);
    }
  }

  Future<String?> reordenarPassos(int origem, int destino) async {
    if (_salvando) return 'Aguarde a operação atual terminar.';
    if (idRefeicao == null) return 'Receita não identificada.';
    if (origem == destino) return null;
    final anteriores = _listPassos.toList();
    final novos = anteriores.toList();
    novos.insert(destino, novos.removeAt(origem));
    runInAction(() {
      _salvando = true;
      _listPassos
        ..clear()
        ..addAll(novos);
    });
    String? erro;
    try {
      await handleApiCall(
        receitaRepository.reordenarPassos(
          idRefeicao: idRefeicao!,
          ids: novos.map((item) => item.id).toList(),
        ),
        onSuccess: (result) => runInAction(() {
          _listPassos
            ..clear()
            ..addAll(result);
        }),
        onError: (message) {
          erro = message;
          runInAction(() {
            _listPassos
              ..clear()
              ..addAll(anteriores);
          });
        },
      );
      return erro;
    } finally {
      runInAction(() => _salvando = false);
    }
  }

  @computed
  bool get todasAsListasEstaoVazias =>
      _listIngredientes.isEmpty && _listPassos.isEmpty;
}
