import 'package:flutter/material.dart';

class ImagemCategoria extends StatelessWidget {
  final String? url;
  const ImagemCategoria({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final uri = Uri.tryParse(url ?? '');
    final valid =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: 32,
          color: colors.onSurfaceVariant,
        ),
      ),
    );
    if (!valid) return placeholder;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : placeholder,
      errorBuilder: (_, error, stackTrace) => placeholder,
    );
  }
}
