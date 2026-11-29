import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../../models/receita/receita_response_dto.dart';
import '../../models/compras/compra_item.dart';
import '../../models/receita/item_receita.dart';
import '../../models/cardapio/cardapio_item.dart';

class OrganizacaoException implements Exception {
  final String message;
  const OrganizacaoException(this.message);
  @override
  String toString() => message;
}

class OrganizacaoRepository {
  final DioForNative client;
  OrganizacaoRepository(this.client);
  Future<T> _request<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic) parse,
  ) async {
    try {
      return parse((await request()).data);
    } on DioException catch (error) {
      final data = error.response?.data;
      final message = data is Map && data['message'] is String
          ? data['message'] as String
          : data is String && data.isNotEmpty && data.length < 300
          ? data
          : 'Não foi possível concluir. Verifique a conexão e tente novamente.';
      throw OrganizacaoException(message);
    }
  }

  List<ReceitaResponseDTO> _receitas(dynamic data) => (data as List)
      .map((item) => ReceitaResponseDTO.fromJson(item as Map<String, dynamic>))
      .toList();
  List<CompraItem> _compras(dynamic data) => (data as List)
      .map((item) => CompraItem.fromJson(item as Map<String, dynamic>))
      .toList();
  Future<List<ReceitaResponseDTO>> receitas() =>
      _request(() => client.get('receitas'), _receitas);
  Future<ReceitaResponseDTO> receita(int id) => _request(
    () => client.get('receitas/$id'),
    (j) => ReceitaResponseDTO.fromJson(Map<String, dynamic>.from(j as Map)),
  );
  Future<List<CardapioItem>> cardapio(DateTime inicio) => _request(
    () => client.get(
      'cardapio',
      queryParameters: {'inicio': dataCardapio(inicio)},
    ),
    (j) => (j as List)
        .map((i) => CardapioItem.fromJson(Map<String, dynamic>.from(i as Map)))
        .toList(),
  );
  Future<CardapioItem> salvarCardapio(
    DateTime dia,
    String refeicao,
    int receita,
    int porcoes,
  ) => _request(
    () => client.put(
      'cardapio',
      data: {
        'dia': dataCardapio(dia),
        'refeicao': refeicao,
        'receitaId': receita,
        'porcoes': porcoes,
      },
    ),
    (j) => CardapioItem.fromJson(Map<String, dynamic>.from(j as Map)),
  );
  Future<void> removerCardapio(int id) =>
      _request(() => client.delete('cardapio/$id'), (_) {});
  Future<int> comprasCardapio(DateTime inicio) => _request(
    () =>
        client.post('cardapio/compras', data: {'inicio': dataCardapio(inicio)}),
    (j) => (j['refeicoesAdicionadas'] as num).toInt(),
  );
  Future<List<ReceitaResponseDTO>> favoritas() =>
      _request(() => client.get('receitas/favoritas'), _receitas);
  Future<ReceitaResponseDTO> favorito(int id, bool valor) => _request(
    () => client.put('receitas/$id/favorito', data: {'favorito': valor}),
    (data) => ReceitaResponseDTO.fromJson(data as Map<String, dynamic>),
  );
  Future<List<CompraItem>> compras() =>
      _request(() => client.get('lista-compras'), _compras);
  Future<List<CompraItem>> adicionarReceitas(List<ReceitaCompra> receitas) =>
      _request(
        () => client.post(
          'lista-compras/receitas',
          data: {'receitas': receitas.map((item) => item.toJson()).toList()},
        ),
        _compras,
      );
  Future<List<CompraItem>> adicionarItem(ItemEdicao item) => _request(
    () => client.post('lista-compras', data: item.toJson()),
    _compras,
  );
  Future<void> marcar(int id, bool comprado) => _request(
    () => client.put('lista-compras/$id', data: {'comprado': comprado}),
    (_) {},
  );
  Future<void> remover(int id) =>
      _request(() => client.delete('lista-compras/$id'), (_) {});
  Future<void> limparComprados() =>
      _request(() => client.delete('lista-compras/comprados'), (_) {});
}
