import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app_module.dart';
import '../../config/theme/theme.dart' as app_theme;
import '../../config/theme/components/botao_tema.dart';
import '../../repository/auth/auth_repository.dart';

class EntrarPage extends StatefulWidget {
  const EntrarPage({super.key});
  @override
  State<EntrarPage> createState() => _EntrarPageState();
}

class _EntrarPageState extends State<EntrarPage> {
  final form = GlobalKey<FormState>();
  final nome = TextEditingController(),
      email = TextEditingController(),
      senha = TextEditingController(),
      confirmacao = TextEditingController();
  bool cadastro = false, ocultar = true, salvando = false;
  String? erro;
  @override
  void dispose() {
    nome.dispose();
    email.dispose();
    senha.dispose();
    confirmacao.dispose();
    super.dispose();
  }

  Future<void> enviar() async {
    if (salvando || !(form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      await Modular.get<AuthRepository>().entrar(
        email: email.text,
        senha: senha.text,
        nome: cadastro ? nome.text : null,
      );
      if (mounted) Modular.to.navigate(routeCategoria);
    } catch (e) {
      if (mounted) {
        setState(() => erro = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  void alternar(bool criar) {
    if (salvando || cadastro == criar) return;
    final emailAtual = email.text;
    final nomeAtual = nome.text;
    form.currentState?.reset();
    email.text = emailAtual;
    nome.text = nomeAtual;
    senha.clear();
    confirmacao.clear();
    setState(() {
      cadastro = criar;
      erro = null;
      ocultar = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tema = app_theme.Theme.entrada(Theme.of(context));
    final cores = tema.colorScheme;
    return Theme(
      data: tema,
      child: Builder(
        builder: (context) => PopScope(
          canPop: !salvando,
          child: Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              toolbarHeight: 44,
              actions: const [BotaoTema(), SizedBox(width: 12)],
            ),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final amplo = constraints.maxWidth >= 900;
                  final teclado = MediaQuery.viewInsetsOf(context).bottom > 0;
                  return SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: amplo ? 40 : 20,
                            vertical: amplo ? 40 : 20,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1080),
                            child: amplo
                                ? DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: cores.surface,
                                      borderRadius: BorderRadius.circular(32),
                                      border: Border.all(
                                        color: cores.outlineVariant,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x0D765347),
                                          blurRadius: 40,
                                          offset: Offset(0, 16),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.all(40),
                                            child: marca(context, 330, true),
                                          ),
                                        ),
                                        Expanded(
                                          child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              32,
                                              40,
                                              40,
                                              40,
                                            ),
                                            child: formulario(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      marca(
                                        context,
                                        teclado ? 110 : 205,
                                        false,
                                      ),
                                      const SizedBox(height: 20),
                                      Container(
                                        constraints: const BoxConstraints(
                                          maxWidth: 460,
                                        ),
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          color: cores.surface,
                                          borderRadius: BorderRadius.circular(
                                            28,
                                          ),
                                          border: Border.all(
                                            color: cores.outlineVariant,
                                          ),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x08765347),
                                              blurRadius: 24,
                                              offset: Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: formulario(context),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Feito para guardar e compartilhar bons sabores.',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: cores.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget marca(BuildContext context, double tamanho, bool amplo) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/images/mae_wb.png',
        height: tamanho,
        width: tamanho,
        fit: BoxFit.contain,
        semanticLabel: 'Receitas da Francisca. Sabores que acolhem.',
      ),
      if (amplo) ...[
        const SizedBox(height: 24),
        Text(
          'Receitas com história.\nSabores que acolhem.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
        ),
        const SizedBox(height: 16),
        Text(
          'Um cantinho para suas receitas favoritas\ne os sabores de todos os dias.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.6,
          ),
        ),
      ],
    ],
  );

  Widget formulario(BuildContext context) => AutofillGroup(
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                aba(context, 'Entrar', false),
                aba(context, 'Criar conta', true),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            cadastro ? 'Seu lugar à mesa.' : 'Que bom ter você aqui.',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700, height: 1.2),
          ),
          const SizedBox(height: 10),
          Text(
            cadastro
                ? 'Crie sua conta para guardar favoritos e organizar suas compras.'
                : 'Entre para encontrar seus favoritos e continuar de onde parou.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),
          if (cadastro) ...[
            TextFormField(
              key: const ValueKey('nome'),
              controller: nome,
              enabled: !salvando,
              maxLength: 100,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(
                labelText: 'Seu nome',
                prefixIcon: Icon(Icons.person),
                counterText: '',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Informe seu nome' : null,
            ),
            const SizedBox(height: 16),
          ],
          TextFormField(
            key: const ValueKey('email'),
            controller: email,
            enabled: !salvando,
            maxLength: 254,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              hintText: 'voce@exemplo.com',
              prefixIcon: Icon(Icons.mail),
              counterText: '',
            ),
            validator: (v) =>
                v == null ||
                    !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v.trim())
                ? 'Informe um email válido'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('senha'),
            controller: senha,
            enabled: !salvando,
            obscureText: ocultar,
            maxLength: 128,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: cadastro
                ? TextInputAction.next
                : TextInputAction.done,
            onFieldSubmitted: cadastro ? null : (_) => enviar(),
            autofillHints: [
              cadastro ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: 'Senha',
              prefixIcon: const Icon(Icons.lock),
              counterText: '',
              helperText: cadastro ? 'Pelo menos 10 caracteres.' : null,
              suffixIcon: IconButton(
                tooltip: ocultar ? 'Mostrar senha' : 'Ocultar senha',
                onPressed: salvando
                    ? null
                    : () => setState(() => ocultar = !ocultar),
                icon: Icon(
                  ocultar ? Icons.visibility : Icons.visibility_off,
                  size: 21,
                ),
              ),
            ),
            validator: (v) => v == null || v.isEmpty
                ? 'Informe sua senha'
                : cadastro && v.length < 10
                ? 'Use pelo menos 10 caracteres'
                : null,
          ),
          if (cadastro) ...[
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('confirmacao'),
              controller: confirmacao,
              enabled: !salvando,
              obscureText: ocultar,
              maxLength: 128,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => enviar(),
              autofillHints: const [AutofillHints.newPassword],
              decoration: const InputDecoration(
                labelText: 'Confirme sua senha',
                prefixIcon: Icon(Icons.lock),
                counterText: '',
              ),
              validator: (v) =>
                  v != senha.text ? 'As senhas não coincidem' : null,
            ),
          ],
          if (erro != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info,
                        size: 20,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          erro!,
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: salvando ? null : enviar,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (salvando) ...[
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Flexible(
                  child: Text(
                    salvando
                        ? 'Aguarde...'
                        : cadastro
                        ? 'Criar minha conta'
                        : 'Entrar',
                    textAlign: TextAlign.center,
                  ),
                ),
                if (!salvando) ...[
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward, size: 19),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: salvando ? null : () => alternar(!cadastro),
            child: Text(
              cadastro
                  ? 'Já tem conta? Entre aqui'
                  : 'Primeira visita? Crie sua conta',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ),
  );

  Widget aba(BuildContext context, String texto, bool criar) {
    final ativa = cadastro == criar;
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: ativa
              ? Theme.of(context).colorScheme.surfaceContainerHigh
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: ativa
              ? const [
                  BoxShadow(
                    color: Color(0x0D765347),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: TextButton(
          style: TextButton.styleFrom(
            foregroundColor: ativa
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: salvando ? null : () => alternar(criar),
          child: Text(
            texto,
            style: TextStyle(
              fontWeight: ativa ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
