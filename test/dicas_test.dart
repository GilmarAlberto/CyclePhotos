import 'package:cyclephotos/dicas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('dicas aparecem uma vez, avançam e fecham', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final alvo = GlobalKey();
    late BuildContext ctx;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (c) {
        ctx = c;
        return Scaffold(body: SizedBox(key: alvo, width: 50, height: 50));
      }),
    ));
    final passos = [
      DicaPasso(alvo: alvo, titulo: 'Um', texto: 'a'),
      DicaPasso(alvo: alvo, titulo: 'Dois', texto: 'b'),
    ];

    mostrarDicasUmaVez(ctx, kDicasInicio, passos);
    await tester.pumpAndSettle();
    expect(find.text('Um'), findsOneWidget);
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();
    expect(find.text('Dois'), findsNothing);

    mostrarDicasUmaVez(ctx, kDicasInicio, passos);
    await tester.pumpAndSettle();
    expect(find.text('Um'), findsNothing);

    // O botão "?" mostra de novo, e "Pular" fecha.
    mostrarDicas(ctx, passos);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();
    expect(find.text('Um'), findsNothing);
  });
}
