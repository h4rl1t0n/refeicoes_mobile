import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../config/theme/components/imagem_remota.dart';
import '../../../config/theme/components/escolher_imagem.dart';
import '../../../enumeration/dificuldade.dart';
import '../../../models/receita/receita_model.dart';
import '../../../models/receita/receita_response_dto.dart';
import '../refeicoes_categoria_controller.dart';

class AdicionarRefeicaoCategoriaDialog extends StatefulWidget {
  final RefeicoesCategoriaController controller;
  final ReceitaResponseDTO? receita;
  const AdicionarRefeicaoCategoriaDialog({
    super.key,
    required this.controller,
    this.receita,
  });
  @override
  State<AdicionarRefeicaoCategoriaDialog> createState() =>
      _AdicionarRefeicaoCategoriaDialogState();
}

class _AdicionarRefeicaoCategoriaDialogState
    extends State<AdicionarRefeicaoCategoriaDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titulo;
  late final TextEditingController descricao;
  late final TextEditingController tempo;
  late final TextEditingController porcoes;
  late Dificuldade dificuldade;
  String? imagem;
  String? erro;
  bool salvando = false;
  bool get editando => widget.receita != null;

  @override
  void initState() {
    super.initState();
    final receita = widget.receita;
    titulo = TextEditingController(text: receita?.titulo);
    descricao = TextEditingController(text: receita?.descricao);
    tempo = TextEditingController(text: receita?.tempoPreparo?.toString());
    porcoes = TextEditingController(text: (receita?.porcoes ?? 1).toString());
    imagem = receita?.imagemUrl;
    dificuldade = Dificuldade.values.firstWhere(
      (item) => item.descricao == receita?.dificuldade,
      orElse: () => Dificuldade.facil,
    );
  }

  @override
  void dispose() {
    titulo.dispose();
    descricao.dispose();
    tempo.dispose();
    porcoes.dispose();
    super.dispose();
  }

  Future<void> selecionarImagem() async {
    FocusScope.of(context).unfocus();
    final url = await escolherImagem(context);
    if (mounted && url != null) {
      setState(() {
        imagem = url;
        erro = null;
      });
    }
  }

  Future<void> salvar() async {
    if (salvando || !(formKey.currentState?.validate() ?? false)) return;
    final uri = Uri.tryParse(imagem ?? '');
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      setState(() => erro = 'Selecione uma imagem válida para a receita.');
      return;
    }
    if (editando && widget.receita?.id == null) {
      setState(() => erro = 'Receita não identificada. Atualize a lista.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      salvando = true;
      erro = null;
    });
    final dados = ReceitaModel()
      ..titulo = titulo.text.trim()
      ..descricao = descricao.text.trim()
      ..tempoPreparo = int.parse(tempo.text)
      ..porcoes = int.parse(porcoes.text)
      ..dificuldade = dificuldade.descricao
      ..imagemUrl = imagem;
    try {
      final mensagem = await widget.controller.salvarReceita(
        receita: dados,
        id: widget.receita?.id,
      );
      if (!mounted) return;
      setState(() {
        salvando = false;
        erro = mensagem;
      });
      if (mensagem == null) Navigator.of(context).pop(true);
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
  String? positivo(String? value) {
    final numero = int.tryParse(value ?? '');
    return numero == null || numero <= 0 || numero > 2147483647
        ? 'Informe um número inteiro maior que zero'
        : null;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !salvando,
    child: AlertDialog(
      title: Text(editando ? 'Editar receita' : 'Nova receita'),
      scrollable: true,
      content: SizedBox(
        width: 400,
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                editando
                    ? 'Atualize os detalhes da receita.'
                    : 'Um novo sabor para o seu receituário.',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: titulo,
                enabled: !salvando,
                maxLength: 255,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.sentences,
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
              const SizedBox(height: 16),
              TextFormField(
                controller: tempo,
                enabled: !salvando,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Tempo de preparo',
                  suffixText: 'min',
                ),
                validator: positivo,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: porcoes,
                enabled: !salvando,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Rendimento em porções',
                  helperText: 'As quantidades dos ingredientes devem corresponder a este rendimento.',
                ),
                validator: positivo,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Dificuldade>(
                initialValue: dificuldade,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Dificuldade'),
                items: const [
                  DropdownMenuItem(
                    value: Dificuldade.facil,
                    child: Text('Fácil'),
                  ),
                  DropdownMenuItem(
                    value: Dificuldade.medio,
                    child: Text('Médio'),
                  ),
                  DropdownMenuItem(
                    value: Dificuldade.dificil,
                    child: Text('Difícil'),
                  ),
                ],
                onChanged: salvando
                    ? null
                    : (value) {
                        if (value != null) setState(() => dificuldade = value);
                      },
              ),
              const SizedBox(height: 24),
              Text(
                'Imagem de capa',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Card(
                child: SizedBox(
                  height: 180,
                  child: imagem == null
                      ? const Center(
                          child: Icon(Icons.add_photo_alternate, size: 36),
                        )
                      : ImagemRemota(url: imagem),
                ),
              ),
              TextButton.icon(
                onPressed: salvando ? null : selecionarImagem,
                icon: const Icon(Icons.photo_library),
                label: Text(
                  imagem == null ? 'Escolher imagem' : 'Trocar imagem',
                ),
              ),
              if (erro != null)
                Text(
                  erro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
              : Icon(editando ? Icons.check : Icons.add),
          label: Text(
            salvando
                ? 'Salvando...'
                : editando
                ? 'Salvar alterações'
                : 'Criar receita',
          ),
        ),
      ],
    ),
  );
}
