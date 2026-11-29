class ItemReceita {
  final int id;
  final String item;
  final double? quantidade;
  final String? unidade;
  final int? ordem;

  const ItemReceita({
    required this.id,
    required this.item,
    this.quantidade,
    this.unidade,
    this.ordem,
  });

  factory ItemReceita.fromJson(Map<String, dynamic> json) => ItemReceita(
    id: (json['id'] as num).toInt(),
    item: json['item'] as String,
    quantidade: (json['quantidade'] as num?)?.toDouble(),
    unidade: json['unidade'] as String?,
    ordem: (json['ordem'] as num?)?.toInt(),
  );

  String descricao({double fator = 1}) {
    final partes = <String>[];
    if (quantidade != null) {
      final valor = (quantidade! * fator)
          .toStringAsFixed(3)
          .replaceFirst(RegExp(r'\.?0+$'), '');
      partes.add(valor.replaceAll('.', ','));
    }
    if (unidade?.isNotEmpty ?? false) partes.add(unidade!);
    partes.add(item);
    return partes.join(' ');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'item': item,
    'quantidade': quantidade,
    'unidade': unidade,
    'ordem': ordem,
  };
}

class ItemEdicao {
  final String item;
  final double? quantidade;
  final String? unidade;
  const ItemEdicao({required this.item, this.quantidade, this.unidade});
  Map<String, dynamic> toJson() => {
    'item': item,
    'quantidade': quantidade,
    'unidade': unidade,
  };
}
