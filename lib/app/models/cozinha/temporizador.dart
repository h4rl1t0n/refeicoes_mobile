class Temporizador {
  final int id;
  final String titulo;
  final DateTime fim;
  final bool exato;
  const Temporizador({
    required this.id,
    required this.titulo,
    required this.fim,
    required this.exato,
  });
  Duration restante(DateTime agora) {
    final diferenca = fim.difference(agora);
    return diferenca.isNegative ? Duration.zero : diferenca;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titulo': titulo,
    'fim': fim.toUtc().toIso8601String(),
    'exato': exato,
  };
  factory Temporizador.fromJson(Map<String, dynamic> j) => Temporizador(
    id: (j['id'] as num).toInt(),
    titulo: j['titulo'] as String,
    fim: DateTime.parse(j['fim'] as String),
    exato: j['exato'] == true,
  );
}

String relogioCozinha(Duration d) {
  final segundos = (d.inMilliseconds + 999) ~/ 1000;
  return '${(segundos ~/ 3600).toString().padLeft(2, '0')}:${((segundos % 3600) ~/ 60).toString().padLeft(2, '0')}:${(segundos % 60).toString().padLeft(2, '0')}';
}
