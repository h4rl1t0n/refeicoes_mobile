import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../config/theme/components/escolher_imagem.dart';
import '../../../models/categoria/categoria_model.dart';
import '../categoria_controller.dart';
import 'imagem_categoria.dart';

class AdicionarCategoriaDialog extends StatefulWidget {
  final CategoriaController controller;
  const AdicionarCategoriaDialog({super.key, required this.controller});

  @override
  State<AdicionarCategoriaDialog> createState() =>
      _AdicionarCategoriaDialogState();
}

class _AdicionarCategoriaDialogState extends State<AdicionarCategoriaDialog> {
  CategoriaController get controller => widget.controller;
  String? get imagemSelecionada => controller.imagemSelecionada;
  bool get imagemError => controller.imagemError;

  late GlobalKey<FormState> formKey;
  late TextEditingController tituloTEC;
  late TextEditingController descricaoTEC;

  @override
  void initState() {
    formKey = GlobalKey<FormState>();

    tituloTEC = TextEditingController();
    descricaoTEC = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    controller.setImage(null);
    controller.setImageError(false);
    tituloTEC.dispose();
    descricaoTEC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.create_new_folder,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Nova categoria', style: theme.textTheme.titleLarge),
          ),
        ],
      ),
      scrollable: true,
      content: SizedBox(
        width: 400,
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Organize suas refeições com um nome e uma imagem de capa.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: tituloTEC,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  hintText: 'Ex.: Almoço da semana',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Informe o nome da categoria'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: descricaoTEC,
                minLines: 2,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'O que você vai reunir nesta categoria?',
                  alignLabelWithHint: true,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Informe a descrição da categoria'
                    : null,
              ),
              const SizedBox(height: 24),
              Text('Imagem de capa', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Observer(
                builder: (_) {
                  final imagem = imagemSelecionada;
                  final erro = imagemError;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Material(
                          color: theme.colorScheme.surfaceContainerLow,
                          child: InkWell(
                            onTap: selecionarImagem,
                            child: SizedBox(
                              height: 180,
                              child: imagem == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate,
                                          size: 36,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(height: 8),
                                        const Text('Escolher uma imagem'),
                                      ],
                                    )
                                  : ImagemCategoria(url: imagem),
                            ),
                          ),
                        ),
                      ),
                      if (imagem != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: selecionarImagem,
                            icon: const Icon(Icons.photo_library, size: 18),
                            label: const Text('Trocar imagem'),
                          ),
                        ),
                      if (erro)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            'Selecione uma imagem disponível',
                            style: TextStyle(
                              color: theme.colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          onPressed: salvarCategoria,
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Criar categoria'),
        ),
      ],
    );
  }

  Future<void> selecionarImagem() async {
    FocusScope.of(context).unfocus();
    final imageURL = await escolherImagem(context);
    if (!mounted || imageURL == null) return;
    controller.setImage(imageURL);
    controller.setImageError(false);
  }

  Future<void> salvarCategoria() async {
    FocusScope.of(context).unfocus();

    final formIsValid = formKey.currentState?.validate() ?? false;
    final imageIsValid = controller.imagemSelecionada != null;

    if (!imageIsValid) {
      controller.setImageError(true);
    }

    if (formIsValid && imageIsValid) {
      final categoria = CategoriaModel();
      categoria.titulo = tituloTEC.text.trim();
      categoria.descricao = descricaoTEC.text.trim();
      categoria.imagemUrl = controller.imagemSelecionada;

      Modular.to.pop();
      await controller.criarNovaCategoria(categoria: categoria);
      controller.setImage(null);
    }
  }
}
