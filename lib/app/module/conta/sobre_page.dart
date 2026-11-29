import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SobrePage extends StatefulWidget {
  const SobrePage({super.key});
  @override
  State<SobrePage> createState() => _SobrePageState();
}

class _SobrePageState extends State<SobrePage> {
  late final Future<PackageInfo> info = PackageInfo.fromPlatform();
  static const contato = String.fromEnvironment('SUPPORT_CONTACT', defaultValue: '+55 97 99158-0485');
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sobre o aplicativo')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Image.asset(
              'assets/images/mae_wb.png',
              width: 220,
              height: 220,
              semanticLabel: 'Receitas da Francisca',
            ),
          ),
          const SizedBox(height: 16),
          Text('Receitas da Francisca', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Sabores que acolhem.', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text('By, Hárliton Martins', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          FutureBuilder<PackageInfo>(
            future: info,
            builder: (context, snapshot) => Text(
              snapshot.hasData
                  ? 'Versão ${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                  : snapshot.hasError
                  ? 'Versão indisponível neste dispositivo'
                  : 'Consultando versão...',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 28),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                textAlign: TextAlign.justify,
                'Um cantinho para guardar receitas, descobrir sabores e compartilhar bons momentos. Organize seus favoritos, prepare sua lista de compras e troque receitas nas conversas.',
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: ListTile(
              leading: const Icon(Icons.support_agent),
              title: const Text('Contato para suporte'),
              subtitle: SelectableText(contato.isEmpty ? 'O contato de suporte ainda não foi informado.' : contato),
              trailing: contato.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Copiar contato',
                      icon: const Icon(Icons.copy),
                      onPressed: () async {
                        await Clipboard.setData(const ClipboardData(text: contato));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Contato copiado.')));
                        }
                      },
                    ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => showLicensePage(context: context, applicationName: 'Receitas da Francisca'),
            child: const Text('Licenças de código aberto'),
          ),
        ],
      ),
    ),
  );
}
