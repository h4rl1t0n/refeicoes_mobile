import 'package:flutter/material.dart';

import '../../../models/receita/item_receita.dart';

class AdicionarItemDialog extends StatefulWidget {
  final bool ingrediente;
  final ItemReceita? item;
  final Future<String?> Function(ItemEdicao dados) onSalvar;
  const AdicionarItemDialog({
    super.key,
    required this.ingrediente,
    this.item,
    required this.onSalvar,
  });
  @override
  State<AdicionarItemDialog> createState() => _AdicionarItemDialogState();
}

class _AdicionarItemDialogState extends State<AdicionarItemDialog> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController nome;
  late final TextEditingController quantidade;
  String? unidade;
  bool salvando = false;
  String? erro;
  static const unidades = [
    'g',
    'kg',
    'ml',
    'l',
    'un',
    'colher (sopa)',
    'colher (chá)',
    'xícara',
    'pitada',
    'a gosto',
  ];

  @override
  void initState() {
    super.initState();
    nome = TextEditingController(text: widget.item?.item);
    quantidade = TextEditingController(
      text: widget.item?.quantidade?.toString().replaceAll('.', ',') ?? '',
    );
    unidade = widget.item?.unidade;
  }

  @override
  void dispose() {
    nome.dispose();
    quantidade.dispose();
    super.dispose();
  }

  Future<void> salvar() async {
    if (salvando || !(formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      salvando = true;
      erro = null;
    });
    try {
      final mensagem = await widget.onSalvar(
        ItemEdicao(
          item: nome.text.trim(),
          quantidade: widget.ingrediente
              ? double.tryParse(quantidade.text.trim().replaceAll(',', '.'))
              : null,
          unidade: widget.ingrediente ? unidade : null,
        ),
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

  @override
  Widget build(BuildContext context) {
    final editando = widget.item != null;
    final tipo = widget.ingrediente ? 'ingrediente' : 'passo';
    return PopScope(
      canPop: !salvando,
      child: AlertDialog(
        title: Text('${editando ? 'Editar' : 'Adicionar'} $tipo'),
        scrollable: true,
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: nome,
                  enabled: !salvando,
                  autofocus: true,
                  minLines: widget.ingrediente ? 1 : 2,
                  maxLines: 5,
                  maxLength: 255,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: widget.ingrediente ? 'Ingrediente' : 'Instrução',
                    hintText: widget.ingrediente
                        ? 'Ex.: Farinha de trigo'
                        : null,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Preencha este campo'
                      : null,
                ),
                if (widget.ingrediente) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: quantidade,
                    enabled: !salvando,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantidade (opcional)',
                      hintText: 'Ex.: 200 ou 0,5',
                    ),
                    validator: (value) {
                      final texto = (value ?? '').trim().replaceAll(',', '.');
                      if (texto.isEmpty) return null;
                      final numero = double.tryParse(texto);
                      if (numero == null ||
                          !numero.isFinite ||
                          numero <= 0 ||
                          numero > 999999999.999) {
                        return 'Informe uma quantidade maior que zero';
                      }
                      if (!RegExp(r'^\d+(?:\.\d{1,3})?$').hasMatch(texto)) {
                        return 'Use até três casas decimais';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: unidade,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Unidade'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Sem unidade'),
                      ),
                      for (final valor in {...unidades, ?unidade})
                        DropdownMenuItem(value: valor, child: Text(valor)),
                    ],
                    onChanged: salvando
                        ? null
                        : (value) => setState(() => unidade = value),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Deixe a quantidade vazia para ingredientes a gosto. As medidas são da receita original.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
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
                  : 'Adicionar',
            ),
          ),
        ],
      ),
    );
  }
}
