// Dicas em balões (mesmo formato do CycleCal): cada uma aponta a parte da tela
// de que fala. Aparecem sozinhas uma vez em cada tela; o botão "?" mostra de novo.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Telas que têm dicas próprias.
const kDicasInicio = 'dicas_inicio';
const kDicasAlbum = 'dicas_album';

/// Mostra as dicas da [tela] só na primeira vez.
Future<void> mostrarDicasUmaVez(
    BuildContext context, String tela, List<DicaPasso> passos) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(tela) ?? false) return;
  // Outra tela já está por cima (ex.: álbum reaberto depois de compartilhar).
  if (!context.mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
  await prefs.setBool(tela, true); // marca antes: se fechar o app, não repete
  if (!context.mounted) return;
  await mostrarDicas(context, passos);
}

class DicaPasso {
  final GlobalKey alvo; // a parte da tela que o balão aponta
  final String titulo;
  final String texto;
  const DicaPasso({required this.alvo, required this.titulo, required this.texto});
}

/// Mostra os balões em sequência sobre a tela. Termina em "Entendi" no último,
/// em "Pular" em qualquer um ou no botão Voltar do aparelho.
Future<void> mostrarDicas(BuildContext context, List<DicaPasso> passos) async {
  if (passos.isEmpty) return;
  await showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    pageBuilder: (ctx, _, _) => _DicasOverlay(
        passos: passos, aoTerminar: () => Navigator.of(ctx).pop()),
  );
}

class _DicasOverlay extends StatefulWidget {
  final List<DicaPasso> passos;
  final VoidCallback aoTerminar;
  const _DicasOverlay({required this.passos, required this.aoTerminar});

  @override
  State<_DicasOverlay> createState() => _DicasOverlayState();
}

class _DicasOverlayState extends State<_DicasOverlay> {
  int _i = 0;

  @override
  void initState() {
    super.initState();
    // Na primeira montagem o alvo pode ainda não ter posição: mede de novo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  Rect? _retanguloDoAlvo() {
    final ctx = widget.passos[_i].alvo.currentContext;
    final box = ctx?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _proximo() {
    if (_i >= widget.passos.length - 1) {
      widget.aoTerminar();
    } else {
      setState(() => _i++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passo = widget.passos[_i];
    final alvo = _retanguloDoAlvo()?.inflate(4);
    final tela = MediaQuery.of(context).size;
    final ultimo = _i == widget.passos.length - 1;

    const larguraBalao = 280.0;
    // Balão abaixo do alvo se couber; senão acima. Sem alvo visível, no centro.
    double topo;
    double esq;
    var apontaPraCima = true; // seta no topo do balão (balão abaixo do alvo)
    if (alvo == null) {
      topo = tela.height / 2 - 80;
      esq = (tela.width - larguraBalao) / 2;
    } else {
      final abaixo = alvo.bottom + 14;
      apontaPraCima = abaixo + 170 < tela.height;
      topo = apontaPraCima ? abaixo : (alvo.top - 14 - 160).clamp(8.0, tela.height);
      esq = (alvo.center.dx - larguraBalao / 2)
          .clamp(12.0, tela.width - larguraBalao - 12);
    }
    final setaX = alvo == null
        ? larguraBalao / 2
        : (alvo.center.dx - esq).clamp(20.0, larguraBalao - 20);

    return Stack(
      children: [
        // Fundo escuro com um "buraco" no alvo. Toque no fundo não faz nada
        // (evita fechar sem querer); quem quer sair usa "Pular".
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: CustomPaint(painter: _FundoComBuraco(alvo)),
          ),
        ),
        Positioned(
          top: topo,
          left: esq,
          width: larguraBalao,
          child: Theme(
            data: ThemeData(colorSchemeSeed: Colors.teal),
            child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (apontaPraCima)
                  Padding(
                    padding: EdgeInsets.only(left: setaX - 8),
                    child: const _Seta(paraCima: true),
                  ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(color: Color(0x55000000), blurRadius: 12),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(passo.titulo,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B))),
                      const SizedBox(height: 6),
                      Text(passo.texto,
                          style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.35,
                              color: Color(0xFF334155))),
                      const SizedBox(height: 10),
                      Text('${_i + 1} de ${widget.passos.length}',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF94A3B8))),
                      const SizedBox(height: 4),
                      // Wrap: com fonte grande (acessibilidade) os botões
                      // quebram de linha em vez de estourar o balão.
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          if (!ultimo)
                            TextButton(
                              onPressed: widget.aoTerminar,
                              child: const Text('Pular'),
                            ),
                          FilledButton(
                            onPressed: _proximo,
                            child: Text(ultimo ? 'Entendi' : 'Próximo'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!apontaPraCima)
                  Padding(
                    padding: EdgeInsets.only(left: setaX - 8),
                    child: const _Seta(paraCima: false),
                  ),
              ],
            ),
          ),
          ),
        ),
      ],
    );
  }
}

class _Seta extends StatelessWidget {
  final bool paraCima;
  const _Seta({required this.paraCima});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(16, 9), painter: _SetaPainter(paraCima));
}

class _SetaPainter extends CustomPainter {
  final bool paraCima;
  _SetaPainter(this.paraCima);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path();
    if (paraCima) {
      p
        ..moveTo(0, size.height)
        ..lineTo(size.width / 2, 0)
        ..lineTo(size.width, size.height);
    } else {
      p
        ..moveTo(0, 0)
        ..lineTo(size.width / 2, size.height)
        ..lineTo(size.width, 0);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_SetaPainter old) => old.paraCima != paraCima;
}

class _FundoComBuraco extends CustomPainter {
  final Rect? buraco;
  _FundoComBuraco(this.buraco);

  @override
  void paint(Canvas canvas, Size size) {
    final fundo = Path()..addRect(Offset.zero & size);
    final path = buraco == null
        ? fundo
        : Path.combine(
            PathOperation.difference,
            fundo,
            Path()
              ..addRRect(
                  RRect.fromRectAndRadius(buraco!, const Radius.circular(10))),
          );
    canvas.drawPath(path, Paint()..color = const Color(0xB3000000));
  }

  @override
  bool shouldRepaint(_FundoComBuraco old) => old.buraco != buraco;
}
