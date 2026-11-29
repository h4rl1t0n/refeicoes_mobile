import '../receita/item_receita.dart';

class CompraItem {
  final int id;
  final String item;
  final double? quantidade;
  final String? unidade;
  final bool comprado;
  const CompraItem({
    required this.id,
    required this.item,
    this.quantidade,
    this.unidade,
    required this.comprado,
  });
  factory CompraItem.fromJson(Map<String, dynamic> json) => CompraItem(
    id: (json['id'] as num).toInt(),
    item: json['item'] as String,
    quantidade: (json['quantidade'] as num?)?.toDouble(),
    unidade: json['unidade'] as String?,
    comprado: json['comprado'] == true,
  );
  String get descricao => ItemReceita(
    id: id,
    item: item,
    quantidade: quantidade,
    unidade: unidade,
  ).descricao();
}

class ReceitaCompra {
  final int receitaId;
  final int porcoes;
  const ReceitaCompra({required this.receitaId, required this.porcoes});
  Map<String, dynamic> toJson() => {'receitaId': receitaId, 'porcoes': porcoes};
}
