class NotificacaoDestino {
  static bool pertenceA(Map<String, dynamic> data, Object? usuarioId) {
    if (usuarioId == null) return false;
    final destinatario = data['usuarioId'];
    return destinatario == null ||
        destinatario.toString() == usuarioId.toString();
  }

  static int? conversa(Map<String, dynamic> data) {
    final id = int.tryParse(data['conversaId']?.toString() ?? '');
    return id != null && id > 0 ? id : null;
  }
}
