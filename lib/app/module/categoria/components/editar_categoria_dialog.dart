import 'package:flutter/material.dart';

import '../../../config/theme/components/imagem_remota.dart';
import '../../../config/theme/components/escolher_imagem.dart';
import '../../../models/categoria/categoria_model.dart';
import '../../../models/categoria/categoria_response_dto.dart';
import '../categoria_controller.dart';

class EditarCategoriaDialog extends StatefulWidget {
  final CategoriaResponseDTO categoria;
  final CategoriaController controller;
  const EditarCategoriaDialog({
    super.key,
    required this.categoria,
    required this.controller,
  });
  @override
  State<EditarCategoriaDialog> createState() => _EditarCategoriaDialogState();
}

class _EditarCategoriaDialogState extends State<EditarCategoriaDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titulo;
  late final TextEditingController descricao;
  String? imagem;
  String? erro;
  bool salvando = false;
  @override
  void initState() {
    super.initState();
    titulo = TextEditingController(text: widget.categoria.titulo);
    descricao = TextEditingController(text: widget.categoria.descricao);
    imagem = widget.categoria.imagemUrl;
  }

  @override
  void dispose() {
    titulo.dispose();
    descricao.dispose();
    super.dispose();
  }

  Future<void> selecionarImagem() async {
    final url = await escolherImagem(context);
    if (mounted && url != null) setState(() => imagem = url);
  }

  Future<void> salvar() async {
    if (salvando || !(formKey.currentState?.validate() ?? false)) return;
    final id = widget.categoria.id;
    final uri = Uri.tryParse(imagem ?? '');
    if (id == null ||
        uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      setState(
        () => erro = id == null
            ? 'Categoria sem identificação. Atualize a lista.'
            : 'Escolha uma imagem para a categoria.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      final mensagem = await widget.controller.editarCategoria(
        idCategoria: id,
        categoria: CategoriaModel(
          titulo: titulo.text.trim(),
          descricao: descricao.text.trim(),
          imagemUrl: imagem,
        ),
      );
      if (!mounted) return;
      if (mensagem == null) {
        Navigator.of(context).pop(true);
      } else {
        setState(() {
          salvando = false;
          erro = mensagem;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          salvando = false;
          erro = 'Não foi possível salvar. Tente novamente.';
        });
      }
    }
  }

  String? obrigatorio(String? value) =>
      value == null || value.trim().isEmpty ? 'Preencha este campo' : null;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: !salvando,
      child: AlertDialog(
        title: const Text('Editar categoria'),
        scrollable: true,
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Atualize os detalhes da sua categoria.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: titulo,
                  enabled: !salvando,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Nome'),
                  validator: obrigatorio,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descricao,
                  enabled: !salvando,
                  minLines: 2,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                    alignLabelWithHint: true,
                  ),
                  validator: obrigatorio,
                ),
                const SizedBox(height: 24),
                Text('Imagem de capa', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Card(
                  child: SizedBox(
                    height: 180,
                    child: ImagemRemota(url: imagem),
                  ),
                ),
                TextButton.icon(
                  onPressed: salvando ? null : selecionarImagem,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Trocar imagem'),
                ),
                if (erro != null)
                  Text(
                    erro!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: salvando ? null : () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: salvando ? null : salvar,
            icon: salvando
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            label: Text(salvando ? 'Salvando…' : 'Salvar alterações'),
          ),
        ],
      ),
    );
  }
}
