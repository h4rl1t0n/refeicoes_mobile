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

class ChatMensagem {
  final int id, conversaId, remetenteId;
  final String clienteId, tipo;
  final String? texto;
  final ChatReceita? receita;
  final DateTime criadaEm;
  const ChatMensagem({
    required this.id,
    required this.conversaId,
    required this.remetenteId,
    required this.clienteId,
    required this.tipo,
    this.texto,
    this.receita,
    required this.criadaEm,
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
  );
  String get resumo =>
      receita != null ? 'Receita: ${receita!.titulo}' : texto ?? '';
}

class ChatConversa {
  final int id;
  final ChatPessoa pessoa;
  final ChatMensagem? ultimaMensagem;
  final int naoLidas, ultimaLidaPeloOutro;
  final DateTime atualizadoEm;
  const ChatConversa({
    required this.id,
    required this.pessoa,
    this.ultimaMensagem,
    required this.naoLidas,
    required this.ultimaLidaPeloOutro,
    required this.atualizadoEm,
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
  );
}

class ChatSinal {
  final String tipo;
  final int? conversaId;
  const ChatSinal(this.tipo, [this.conversaId]);
}
