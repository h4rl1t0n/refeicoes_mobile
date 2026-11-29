import '../../models/chat/chat_models.dart';
import '../../models/receita/receita_response_dto.dart';

class ChatArgs {
  final ChatConversa conversa;
  final ReceitaResponseDTO? compartilhar;
  const ChatArgs(this.conversa, {this.compartilhar});
}
