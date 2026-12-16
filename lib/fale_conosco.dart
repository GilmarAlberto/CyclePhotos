// ==============================
// CyclePhotos — "Fale conosco" e "Gostou do CyclePhotos?"
// Mesmo texto e comportamento do CycleCal (Créditos): botão de e-mail
// (abre o app de e-mail via mailto:) e botão "Avaliar na Play Store".
// O pedido automático da janela de avaliação está em avaliacao.dart.
// ==============================

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'avaliacao.dart';
import 'app_version.dart';

const String kContatoEmail = 'cycledev@gmail.com';

Future<void> _abrirEmail(BuildContext context) async {
  final uri = Uri(
    scheme: 'mailto',
    path: kContatoEmail,
    query: 'subject=${Uri.encodeComponent('CyclePhotos ${_versaoSemV()}')}',
  );
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Não foi possível abrir o app de e-mail. '
            'Escreva para $kContatoEmail'),
      ),
    );
  }
}

String _versaoSemV() => kAppVersion.toString().replaceFirst(RegExp(r'^v'), '');

Future<void> _avaliar(BuildContext context) async {
  final ok = await abrirPaginaParaAvaliar();
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Não foi possível abrir a Play Store. '
            'Procure "CyclePhotos" na loja.'),
      ),
    );
  }
}

/// As duas seções, para colocar dentro de qualquer lista/tela.
class FaleConoscoEAvaliacao extends StatelessWidget {
  const FaleConoscoEAvaliacao({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final rotulo = tema.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
      letterSpacing: 1,
      color: tema.colorScheme.onSurfaceVariant,
    );
    final texto = tema.textTheme.bodyMedium?.copyWith(height: 1.5);
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: tema.colorScheme.outlineVariant),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FALE CONOSCO', style: rotulo),
        const SizedBox(height: 8),
        Text(
          'Dúvidas, sugestões ou um bug pra reportar? Escreva pra gente:',
          style: texto,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _abrirEmail(context),
            icon: const Icon(Icons.mail_outline, size: 18),
            label: const Text(kContatoEmail),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF2563EB),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: forma,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('GOSTOU DO CYCLEPHOTOS?', style: rotulo),
        const SizedBox(height: 8),
        Text(
          'Sua avaliação na Play Store ajuda outras '
          'pessoas que querem organizar fotos e vídeos a encontrar o app.',
          style: texto,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _avaliar(context),
            icon: const Icon(Icons.star_outline, size: 18),
            label: const Text('Avaliar na Play Store'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB45309),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: forma,
            ),
          ),
        ),
      ],
    );
  }
}

/// Abre as duas seções numa folha de baixo (telas sem "Sobre").
Future<void> showFaleConoscoModal(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: SingleChildScrollView(child: FaleConoscoEAvaliacao()),
      ),
    ),
  );
}
