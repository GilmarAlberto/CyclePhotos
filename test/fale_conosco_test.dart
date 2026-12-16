import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyclephotos/avaliacao_politica.dart';
import 'package:cyclephotos/fale_conosco.dart';

void main() {
  testWidgets('mostra Fale conosco e pedido de avaliação', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: FaleConoscoEAvaliacao())),
    ));
    expect(find.text('FALE CONOSCO'), findsOneWidget);
    expect(find.text('cycledev@gmail.com'), findsOneWidget);
    expect(find.text('Avaliar na Play Store'), findsOneWidget);
    expect(find.textContaining('Sua avaliação na Play Store ajuda'), findsOneWidget);
  });

  test('política: só pede depois de 7 dias, 5 aberturas e a cada 60 dias', () {
    final hoje = DateTime(2026, 12, 20);
    bool pede({int dias = 10, int aberturas = 6, int? ultimo, bool ok = true}) =>
        deveTentarPedirAvaliacao(
          agora: hoje,
          primeiraAbertura: hoje.subtract(Duration(days: dias)),
          aberturas: aberturas,
          ultimoPedido: ultimo == null ? null : hoje.subtract(Duration(days: ultimo)),
          setupCompleto: ok,
        );
    expect(pede(), isTrue);
    expect(pede(dias: 3), isFalse);
    expect(pede(aberturas: 4), isFalse);
    expect(pede(ultimo: 30), isFalse);
    expect(pede(ultimo: 61), isTrue);
    expect(pede(ok: false), isFalse);
  });
}
