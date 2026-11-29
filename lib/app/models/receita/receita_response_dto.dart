import 'item_receita.dart';

class ReceitaResponseDTO {
  int? id;
  String? titulo;
  String? descricao;
  String? imagemUrl;
  int? tempoPreparo;
  int porcoes = 1;
  bool favorito = false;
  String? dificuldade;
  List<ItemReceita>? ingredientes;
  List<ItemReceita>? passos;

  ReceitaResponseDTO({
    this.id,
    this.titulo,
    this.descricao,
    this.imagemUrl,
    this.tempoPreparo,
    this.dificuldade,
    this.ingredientes,
    this.passos,
  });

  ReceitaResponseDTO.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    titulo = json['titulo'];
    descricao = json['descricao'];
    imagemUrl = json['imagemUrl'];
    tempoPreparo = json['tempoPreparo'];
    porcoes = (json['porcoes'] as num?)?.toInt() ?? 1;
    favorito = json['favorito'] == true;
    dificuldade = json['dificuldade'];
    ingredientes = (json['ingredientes'] as List? ?? [])
        .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
        .toList();
    passos = (json['passos'] as List? ?? [])
        .map((item) => ItemReceita.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['titulo'] = titulo;
    data['descricao'] = descricao;
    data['imagemUrl'] = imagemUrl;
    data['tempoPreparo'] = tempoPreparo;
    data['porcoes'] = porcoes;
    data['favorito'] = favorito;
    data['dificuldade'] = dificuldade;
    data['ingredientes'] = ingredientes?.map((item) => item.toJson()).toList();
    data['passos'] = passos?.map((item) => item.toJson()).toList();
    return data;
  }
}
