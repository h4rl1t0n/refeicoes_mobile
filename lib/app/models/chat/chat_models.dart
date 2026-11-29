class ChatPessoa {
  final int id;
  final String nome;
  final String? fotoUrl;
  const ChatPessoa({required this.id, required this.nome, this.fotoUrl});
  factory ChatPessoa.fromJson(Map<String, dynamic> j) => ChatPessoa(
    id: (j['id'] as num).toInt(),
    nome: j['nome'] as String,
    fotoUrl: j['fotoUrl'] as String?,
  );
}

class ChatReceita {
  final int id;
  final String titulo;
  final String? imagemUrl;
  final bool disponivel;
  const ChatReceita({
    required this.id,
    required this.titulo,
    this.imagemUrl,
    this.disponivel = true,
  });
  factory ChatReceita.fromJson(Map<String, dynamic> j) => ChatReceita(
    id: (j['id'] as num).toInt(),
    titulo: j['titulo'] as String? ?? 'Receita',
    imagemUrl: j['imagemUrl'] as String?,
    disponivel: j['disponivel'] == true,
  );
}

class ChatResposta {
  final int id, remetenteId;
  final String resumo;
  const ChatResposta(this.id, this.remetenteId, this.resumo);
  factory ChatResposta.fromJson(Map<String, dynamic> j) => ChatResposta(
    (j['id'] as num).toInt(),
    (j['remetenteId'] as num).toInt(),
    j['resumo'] as String,
  );
}

class ChatMensagem {
  final int id, conversaId, remetenteId;
  final String clienteId, tipo;
  final String? texto;
  final ChatReceita? receita;
  final DateTime criadaEm;
  final String? fotoUrl;
  final ChatResposta? resposta;
  const ChatMensagem({
    required this.id,
    required this.conversaId,
    required this.remetenteId,
    required this.clienteId,
    required this.tipo,
    this.texto,
    this.receita,
    required this.criadaEm,
    this.fotoUrl,
    this.resposta,
  });
  factory ChatMensagem.fromJson(Map<String, dynamic> j) => ChatMensagem(
    id: (j['id'] as num).toInt(),
    conversaId: (j['conversaId'] as num).toInt(),
    remetenteId: (j['remetenteId'] as num).toInt(),
    clienteId: j['clienteId'] as String,
    tipo: j['tipo'] as String,
    texto: j['texto'] as String?,
    receita: j['receita'] == null
        ? null
        : ChatReceita.fromJson(Map<String, dynamic>.from(j['receita'] as Map)),
    criadaEm: DateTime.parse(j['criadaEm'] as String),
    fotoUrl: j['fotoUrl'] as String?,
    resposta: j['resposta'] == null
        ? null
        : ChatResposta.fromJson(
            Map<String, dynamic>.from(j['resposta'] as Map),
          ),
  );
  String get resumo => fotoUrl != null
      ? (texto?.isNotEmpty == true ? 'Foto: $texto' : 'Foto')
      : receita != null
      ? 'Receita: ${receita!.titulo}'
      : texto ?? '';
}

class ChatConversa {
  final int id;
  final ChatPessoa pessoa;
  final ChatMensagem? ultimaMensagem;
  final int naoLidas, ultimaLidaPeloOutro;
  final DateTime atualizadoEm;
  final bool silenciada;
  const ChatConversa({
    required this.id,
    required this.pessoa,
    this.ultimaMensagem,
    required this.naoLidas,
    required this.ultimaLidaPeloOutro,
    required this.atualizadoEm,
    this.silenciada = false,
  });
  factory ChatConversa.fromJson(Map<String, dynamic> j) => ChatConversa(
    id: (j['id'] as num).toInt(),
    pessoa: ChatPessoa.fromJson(Map<String, dynamic>.from(j['pessoa'] as Map)),
    ultimaMensagem: j['ultimaMensagem'] == null
        ? null
        : ChatMensagem.fromJson(
            Map<String, dynamic>.from(j['ultimaMensagem'] as Map),
          ),
    naoLidas: (j['naoLidas'] as num).toInt(),
    ultimaLidaPeloOutro: (j['ultimaLidaPeloOutro'] as num).toInt(),
    atualizadoEm: DateTime.parse(j['atualizadoEm'] as String),
    silenciada: j['silenciada'] == true,
  );
}

class ChatSinal {
  final String tipo;
  final int? conversaId;
  const ChatSinal(this.tipo, [this.conversaId]);
}
