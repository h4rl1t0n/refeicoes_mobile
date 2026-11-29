import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../config/theme/components/avatar_usuario.dart';
import '../../config/theme/components/escolher_imagem.dart';
import '../../core/sessao_service.dart';
import '../../repository/auth/auth_repository.dart';

class EditarPerfilPage extends StatefulWidget {
  const EditarPerfilPage({super.key});
  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  final form = GlobalKey<FormState>();
  late final TextEditingController nome;
  String? foto, erro;
  bool salvando = false;
  @override
  void initState() {
    super.initState();
    final conta = Modular.get<SessaoService>().usuario;
    nome = TextEditingController(text: conta?['nome'] as String? ?? '');
    foto = conta?['fotoUrl'] as String?;
  }

  @override
  void dispose() {
    nome.dispose();
    super.dispose();
  }

  Future<void> trocarFoto() async {
    final nova = await escolherImagem(context, permitirCatalogo: false);
    if (mounted && nova != null) setState(() => foto = nova);
  }

  Future<void> salvar() async {
    if (salvando || !(form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      await Modular.get<AuthRepository>().atualizarPerfil(nome.text, foto);
      if (mounted) {
        setState(() => salvando = false);
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => erro = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !salvando,
    child: Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: AvatarUsuario(
                  nome: nome.text,
                  fotoUrl: foto,
                  tamanho: 112,
                ),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: salvando ? null : trocarFoto,
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Trocar foto'),
              ),
              if (foto != null)
                TextButton.icon(
                  onPressed: salvando
                      ? null
                      : () => setState(() => foto = null),
                  icon: const Icon(Icons.delete),
                  label: const Text('Remover foto'),
                ),
              const SizedBox(height: 24),
              TextFormField(
                controller: nome,
                enabled: !salvando,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Seu nome',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Informe seu nome' : null,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              const Text(
                'Seu nome e sua foto aparecem nas buscas e nas conversas. Seu email não é exibido no chat.',
              ),
              if (erro != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    erro!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: salvando ? null : salvar,
                icon: salvando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(salvando ? 'Salvando...' : 'Salvar alterações'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
