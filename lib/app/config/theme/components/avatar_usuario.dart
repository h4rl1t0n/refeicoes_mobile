import 'package:flutter/material.dart';

class AvatarUsuario extends StatelessWidget {
  final String nome;
  final String? fotoUrl;
  final double tamanho;
  const AvatarUsuario({
    super.key,
    required this.nome,
    this.fotoUrl,
    this.tamanho = 44,
  });
  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final inicial = nome.trim().isEmpty
        ? '?'
        : nome.trim().characters.first.toUpperCase();
    final fallback = ColoredBox(
      color: cores.primaryContainer,
      child: Center(
        child: Text(
          inicial,
          style: TextStyle(
            color: cores.onPrimaryContainer,
            fontSize: tamanho * .4,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
    final uri = Uri.tryParse(fotoUrl ?? '');
    final temFoto =
        uri != null &&
        ['http', 'https'].contains(uri.scheme) &&
        uri.host.isNotEmpty;
    return Semantics(
      label: 'Foto de $nome',
      child: ClipOval(
        child: SizedBox(
          width: tamanho,
          height: tamanho,
          child: temFoto
              ? Image.network(
                  fotoUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, e, s) => fallback,
                )
              : fallback,
        ),
      ),
    );
  }
}
