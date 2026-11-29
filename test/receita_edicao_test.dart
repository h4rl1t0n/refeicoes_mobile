import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:refeicoes/app/core/dio_failure.dart';
import 'package:refeicoes/app/core/exceptions/failure.dart';
import 'package:refeicoes/app/models/receita/item_receita.dart';
import 'package:refeicoes/app/module/receitas_refeicoes/components/adicionar_item_dialog.dart';
import 'package:refeicoes/app/module/receitas_refeicoes/receitas_refeicoes_controller.dart';
import 'package:refeicoes/app/repository/refeicao_categoria/refeicao_categoria_repository.dart';

class RepositorioTeste extends Fake implements RefeicaoCategoriaRepository {
  bool falhar = false;
  List<int>? idsEnviados;
  final itens = const [
    ItemReceita(id: 1, item: 'Misturar', ordem: 0),
    ItemReceita(id: 2, item: 'Assar', ordem: 1),
  ];
  @override
  Future<Result<List<ItemReceita>, Failure>> findAllPassos({
    required int idRefeicao,
  }) async => Success(itens);
  @override
  Future<Result<List<ItemReceita>, Failure>> reordenarPassos({
    required int idRefeicao,
    required List<int> ids,
  }) async {
    idsEnviados = ids;
    if (falhar) return Error(DioFailure(message: 'Sem conexão'));
    return Success(
      ids.map((id) => itens.firstWhere((item) => item.id == id)).toList(),
    );
  }
}

Future<void> abrirDialog(
  WidgetTester tester,
  AdicionarItemDialog dialog,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                showDialog<bool>(context: context, builder: (_) => dialog),
            child: const Text('Abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  test('ajuste de porções preserva as medidas originais', () {
    const item = ItemReceita(
      id: 1,
      item: 'Farinha',
      quantidade: 200.5,
      unidade: 'g',
    );
    expect(item.descricao(fator: 2), '401 g Farinha');
    expect(item.descricao(fator: .5), '100,25 g Farinha');
    expect(item.quantidade, 200.5);
    expect(const ItemReceita(id: 2, item: 'Sal').descricao(fator: 2), 'Sal');
  });

  test('arraste envia IDs na nova ordem', () async {
    final repo = RepositorioTeste();
    final controller = ReceitasRefeicoesController(repo)..idRefeicao = 10;
    await controller.carregarPassosReceitas();
    expect(await controller.reordenarPassos(0, 1), isNull);
    expect(repo.idsEnviados, [2, 1]);
    expect(controller.listPassos.map((item) => item.id), [2, 1]);
    expect(controller.salvando, isFalse);
  });

  test('falha ao salvar ordem restaura a sequência anterior', () async {
    final repo = RepositorioTeste()..falhar = true;
    final controller = ReceitasRefeicoesController(repo)..idRefeicao = 10;
    await controller.carregarPassosReceitas();
    expect(await controller.reordenarPassos(0, 1), 'Sem conexão');
    expect(controller.listPassos.map((item) => item.id), [1, 2]);
    expect(controller.salvando, isFalse);
  });

  testWidgets('edição envia quantidade decimal e unidade separadas', (
    tester,
  ) async {
    ItemEdicao? enviado;
    await abrirDialog(
      tester,
      AdicionarItemDialog(
        ingrediente: true,
        item: const ItemReceita(
          id: 4,
          item: 'Farinha',
          quantidade: 200,
          unidade: 'g',
        ),
        onSalvar: (dados) async {
          enviado = dados;
          return null;
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(1), '0,5');
    await tester.ensureVisible(find.text('Salvar alterações'));
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(enviado?.item, 'Farinha');
    expect(enviado?.quantidade, .5);
    expect(enviado?.unidade, 'g');
    expect(find.byType(AdicionarItemDialog), findsNothing);
  });

  testWidgets('falha de edição mantém formulário e conteúdo preenchido', (
    tester,
  ) async {
    await abrirDialog(
      tester,
      AdicionarItemDialog(
        ingrediente: false,
        item: const ItemReceita(id: 2, item: 'Misturar'),
        onSalvar: (_) async => 'Sem conexão',
      ),
    );
    await tester.enterText(find.byType(TextFormField), 'Misturar devagar');
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(find.text('Sem conexão'), findsOneWidget);
    expect(find.text('Misturar devagar'), findsOneWidget);
    expect(find.byType(AdicionarItemDialog), findsOneWidget);
  });

  testWidgets('quantidade inválida impede envio', (tester) async {
    var envios = 0;
    await abrirDialog(
      tester,
      AdicionarItemDialog(
        ingrediente: true,
        item: const ItemReceita(id: 4, item: 'Farinha'),
        onSalvar: (_) async {
          envios++;
          return null;
        },
      ),
    );
    await tester.enterText(find.byType(TextFormField).at(1), '-1');
    await tester.ensureVisible(find.text('Salvar alterações'));
    await tester.tap(find.text('Salvar alterações'));
    await tester.pumpAndSettle();
    expect(envios, 0);
    expect(find.text('Informe uma quantidade maior que zero'), findsOneWidget);
  });
}
