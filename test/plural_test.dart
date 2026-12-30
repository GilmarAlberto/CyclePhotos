import 'package:cyclephotos/tamanho.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('singular e plural das mensagens', () {
    expect(textoSelecionados(1), '1 selecionado');
    expect(textoSelecionados(2), '2 selecionados');
    expect(textoEnviados(1, 'X'), '1 item enviado ao Drive (pasta "X") e conferido.');
    expect(textoEnviados(3, 'X'), '3 itens enviados ao Drive (pasta "X") e conferidos.');
    expect(textoApagados(1), '1 item apagado do celular.');
    expect(textoFalhas(1), '1 item não pôde ser enviado e continua no celular.');
    expect(textoFalhas(2), '2 itens não puderam ser enviados e continuam no celular.');
  });
}
