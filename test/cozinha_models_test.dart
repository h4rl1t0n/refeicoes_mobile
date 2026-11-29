import 'package:flutter_test/flutter_test.dart';
import 'package:refeicoes/app/models/cozinha/temporizador.dart';
import 'package:refeicoes/app/models/cardapio/cardapio_item.dart';

void main() {
  test('temporizador restaurado desconta o tempo fora do aplicativo', () {
    final inicio = DateTime.utc(2026, 12, 31, 23, 50);
    final t = Temporizador(
      id: 1500000001,
      titulo: 'Forno',
      fim: inicio.add(const Duration(minutes: 30)),
      exato: true,
    );
    final restaurado = Temporizador.fromJson(t.toJson());
    expect(
      restaurado.restante(inicio.add(const Duration(minutes: 23))),
      const Duration(minutes: 7),
    );
    expect(
      restaurado.restante(inicio.add(const Duration(hours: 2))),
      Duration.zero,
    );
    expect(restaurado.fim, t.fim);
  });
  test('contagem não mostra zero enquanto resta uma fração de segundo', () {
    expect(relogioCozinha(const Duration(milliseconds: 400)), '00:00:01');
    expect(
      relogioCozinha(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '01:02:03',
    );
    expect(relogioCozinha(Duration.zero), '00:00:00');
  });
  test('semana e datas do cardápio não perdem dias na virada do ano', () {
    expect(dataCardapio(segundaCardapio(DateTime(2027, 1, 3))), '2026-12-28');
    expect(dataCardapio(segundaCardapio(DateTime(2027, 1, 4))), '2027-01-04');
  });
}
