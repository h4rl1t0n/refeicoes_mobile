import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/foto_service.dart';
import 'seletor_imagens.dart';

Future<String?> escolherImagem(
  BuildContext context, {
  bool permitirCatalogo = true,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: false,
  enableDrag: false,
  builder: (_) => _EscolherImagem(permitirCatalogo: permitirCatalogo),
);

class _EscolherImagem extends StatefulWidget {
  final bool permitirCatalogo;
  const _EscolherImagem({required this.permitirCatalogo});
  @override
  State<_EscolherImagem> createState() => _EscolherImagemState();
}

class _EscolherImagemState extends State<_EscolherImagem> {
  final service = Modular.get<FotoService>();
  bool enviando = false;
  String? erro;
  Future<void> foto(ImageSource? origem) async {
    if (enviando) return;
    setState(() {
      enviando = true;
      erro = null;
    });
    try {
      final recuperada = service.recuperada;
      final url = origem == null && recuperada != null
          ? await service.enviar(recuperada)
          : origem == null
          ? null
          : await service.escolher(origem);
      if (!mounted) return;
      setState(() => enviando = false);
      if (url != null) {
        if (origem == null) service.recuperada = null;
        Navigator.of(context).pop(url);
      }
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() {
          enviando = false;
          erro = e.code.contains('denied')
              ? 'Permita o acesso à câmera ou às fotos nas configurações do celular.'
              : 'Não foi possível abrir a câmera ou a galeria neste dispositivo.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          enviando = false;
          erro = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  Future<void> catalogo() async {
    final url = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const FractionallySizedBox(
        heightFactor: .75,
        child: SeletorImagens(),
      ),
    );
    if (mounted && url != null) Navigator.of(context).pop(url);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !enviando,
    child: SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          24 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Imagem de capa',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const Text(
              'Tire uma foto, escolha na galeria ou use uma imagem do catálogo.',
            ),
            const SizedBox(height: 16),
            if (enviando)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Preparando e enviando imagem...'),
                  ],
                ),
              ),
            if (erro != null)
              Text(
                erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (service.recuperada != null)
              ListTile(
                enabled: !enviando,
                leading: const Icon(Icons.restore),
                title: const Text('Usar foto recuperada'),
                onTap: () => foto(null),
              ),
            ListTile(
              enabled: !enviando,
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tirar foto'),
              onTap: () => foto(ImageSource.camera),
            ),
            ListTile(
              enabled: !enviando,
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () => foto(ImageSource.gallery),
            ),
            if (widget.permitirCatalogo)
              ListTile(
                enabled: !enviando,
                leading: const Icon(Icons.collections),
                title: const Text('Explorar catálogo'),
                onTap: catalogo,
              ),
            TextButton(
              onPressed: enviando ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    ),
  );
}
