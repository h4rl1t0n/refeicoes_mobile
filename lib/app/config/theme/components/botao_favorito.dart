import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../models/receita/receita_response_dto.dart';
import '../../../repository/organizacao/organizacao_repository.dart';

class BotaoFavorito extends StatefulWidget {
  final ReceitaResponseDTO receita;
  final VoidCallback? onAlterado;
  const BotaoFavorito({super.key, required this.receita, this.onAlterado});
  @override
  State<BotaoFavorito> createState() => _BotaoFavoritoState();
}

class _BotaoFavoritoState extends State<BotaoFavorito> {
  bool salvando = false;
  Future<void> alterar() async {
    if (salvando || widget.receita.id == null) return;
    final receita = widget.receita;
    setState(() => salvando = true);
    try {
      final atualizada = await Modular.get<OrganizacaoRepository>().favorito(
        receita.id!,
        !receita.favorito,
      );
      receita.favorito = atualizada.favorito;
      if (mounted && widget.receita.id == receita.id) {
        widget.receita.favorito = atualizada.favorito;
        setState(() {});
        widget.onAlterado?.call();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    tooltip: widget.receita.favorito
        ? 'Remover dos favoritos'
        : 'Adicionar aos favoritos',
    onPressed: salvando ? null : alterar,
    icon: salvando
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(
            Icons.favorite,
            color: widget.receita.favorito
                ? Colors.orange
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
  );
}
