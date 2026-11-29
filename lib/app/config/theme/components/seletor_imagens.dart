import 'package:flutter/material.dart';

import '../../../models/images/imagens.dart';

class SeletorImagens extends StatefulWidget {
  const SeletorImagens({super.key});

  @override
  State<SeletorImagens> createState() => _SeletorImagensState();
}

class _SeletorImagensState extends State<SeletorImagens> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          spacing: 13,
          children: [
            Text(
              'Selecione uma Imagem',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontSize: 20),
            ),
            Flexible(
              child: GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: listaDeImagens.length,
                itemBuilder: (context, index) {
                  final imagem = listaDeImagens[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imagem.url,
                      fit: BoxFit.cover,
                      frameBuilder: (context, child, frame, synchronous) {
                        if (frame == null) {
                          return const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        }
                        return Semantics(
                          button: true,
                          label: 'Selecionar imagem ${index + 1}',
                          child: InkWell(
                            onTap: () => Navigator.of(context).pop(imagem.url),
                            child: child,
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => ColoredBox(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerLow,
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image),
                            SizedBox(height: 4),
                            Text(
                              'Indisponível',
                              style: TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
