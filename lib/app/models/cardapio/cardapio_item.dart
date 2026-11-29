String dataCardapio(DateTime data) =>
    '${data.year.toString().padLeft(4, '0')}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}';
DateTime segundaCardapio(DateTime data) =>
    DateTime(data.year, data.month, data.day - data.weekday + 1);

class CardapioItem {
  final int id, porcoes;
  final DateTime dia;
  final String refeicao, titulo;
  final int? receitaId;
  final bool disponivel, comprasGeradas;
  const CardapioItem({
    required this.id,
    required this.porcoes,
    required this.dia,
    required this.refeicao,
    required this.titulo,
    this.receitaId,
    required this.disponivel,
    required this.comprasGeradas,
  });
  factory CardapioItem.fromJson(Map<String, dynamic> j) => CardapioItem(
    id: (j['id'] as num).toInt(),
    porcoes: (j['porcoes'] as num).toInt(),
    dia: DateTime.parse(j['dia'] as String),
    refeicao: j['refeicao'] as String,
    titulo: j['titulo'] as String,
    receitaId: (j['receitaId'] as num?)?.toInt(),
    disponivel: j['disponivel'] == true,
    comprasGeradas: j['comprasGeradas'] == true,
  );
}
