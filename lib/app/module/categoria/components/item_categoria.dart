import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../../app_module.dart';
import '../../../models/categoria/categoria_response_dto.dart';
import '../categoria_controller.dart';
import 'opcoes_categoria_bootom_sheet.dart';
import 'imagem_categoria.dart';
import '../../../config/theme/theme.dart' show PhotoCardTheme;

class ItemCategoria extends StatefulWidget {
  final CategoriaController controller;
  final CategoriaResponseDTO categoria;

  const ItemCategoria({
    required this.categoria,
    super.key,
    required this.controller,
  });

  @override
  State<ItemCategoria> createState() => _ItemCategoriaState();
}

class _ItemCategoriaState extends State<ItemCategoria> {
  CategoriaController get controller => widget.controller;
  CategoriaResponseDTO get categoria => widget.categoria;

  @override
  Widget build(BuildContext context) {
    final photo = Theme.of(context).extension<PhotoCardTheme>()!;
    return Card(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImagemCategoria(url: categoria.imagemUrl),
          DecoratedBox(decoration: BoxDecoration(gradient: photo.gradient)),
          Positioned(
            left: 18,
            right: 18,
            bottom: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoria.titulo ?? 'Categoria',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: photo.title,
                ),
                const SizedBox(height: 8),
                Text(
                  categoria.descricao ?? 'Explore suas receitas',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: photo.description,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: Text('Ver receitas', style: photo.action)),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: photo.foreground,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: abrirTelaRefeicaoCategoria,
                onLongPress: abrirOpcoesCategoriaBootomSheet,
                onDoubleTap: abrirOpcoesCategoriaBootomSheet,
              ),
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: IconButton.filledTonal(
              tooltip: 'Opções da categoria',
              onPressed: abrirOpcoesCategoriaBootomSheet,
              style: IconButton.styleFrom(
                backgroundColor: photo.actionBackground,
                foregroundColor: photo.foreground,
              ),
              icon: const Icon(Icons.more_horiz_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> abrirTelaRefeicaoCategoria() async {
    await Modular.to.pushNamed(routeRefeicaoCategoria, arguments: categoria);
    await controller.loadingListCategorias();
  }

  void abrirOpcoesCategoriaBootomSheet() async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return OpcoesCategoriaBootomSheet(
          categoria: categoria,
          controller: controller,
        );
      },
    );
  }
}
