// ==============================
// CyclePhotos — Avaliação na Play Store — v1.16.0
//
// Dois pontos de entrada:
// - registrarAberturaEPedirAvaliacao(): chamado a cada abertura pelo
//   calendário. Conta a abertura e, se a política (avaliacao_politica.dart)
//   deixar, pede a janela nativa da In-App Review API do Google.
// - abrirPaginaParaAvaliar(): botão fixo "Avaliar na Play Store" nos
//   Créditos — abre a página do app na loja.
//
// Mesma pegada do ads.dart/notifications.dart: falha em silêncio, try/catch
// em tudo, nunca lança nem segura a UI. A janela nativa só existe no Android
// (e só em app instalado pela Play — APK avulso não mostra nada, e o Google
// não avisa se a pessoa avaliou nem a nota). Fora do Android o contador
// nem roda; o botão dos Créditos cai pro link web da loja.
//
// Os contadores ficam em chaves próprias do shared_preferences, fora do blob
// `cyclecal_user` — não são dado do perfil, então não entram no
// migrateUser() nem são apagados pelo reset do admin.
// ==============================

import 'dart:io' show Platform;

import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'avaliacao_politica.dart';

const String _kPrimeiraAbertura = 'cyclephotos_review_primeira_abertura';
const String _kAberturas = 'cyclephotos_review_aberturas';
const String _kUltimoPedido = 'cyclephotos_review_ultimo_pedido';

const Duration _kEsperaAntesDoPedido = Duration(seconds: 3);

const String _kPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=br.com.cycledev.cyclephotos';

bool get _supported {
  try {
    return Platform.isAndroid;
  } catch (_) {
    return false;
  }
}

// ==============================
// registrarAberturaEPedirAvaliacao()
// Fire-and-forget: conta a abertura e, se for a hora, pede a avaliação.
// ==============================

Future<void> registrarAberturaEPedirAvaliacao({
  required bool setupCompleto,
}) async {
  if (!_supported) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    final agora = DateTime.now();

    var primeira = DateTime.tryParse(prefs.getString(_kPrimeiraAbertura) ?? '');
    if (primeira == null) {
      primeira = agora;
      await prefs.setString(_kPrimeiraAbertura, agora.toIso8601String());
    }
    final aberturas = (prefs.getInt(_kAberturas) ?? 0) + 1;
    await prefs.setInt(_kAberturas, aberturas);
    final ultimo = DateTime.tryParse(prefs.getString(_kUltimoPedido) ?? '');

    if (!deveTentarPedirAvaliacao(
      agora: agora,
      primeiraAbertura: primeira,
      aberturas: aberturas,
      ultimoPedido: ultimo,
      setupCompleto: setupCompleto,
    )) {
      return;
    }

    // Espera uns segundos pra janela não cobrir o calendário logo que ele
    // aparece. Fica aqui (depois do `_supported`) e não no calendário pra
    // não deixar timer pendente sob `flutter test`.
    await Future<void>.delayed(_kEsperaAntesDoPedido);

    final review = InAppReview.instance;
    if (!await review.isAvailable()) return;
    // Grava antes de pedir: se a API não mostrar nada (quota do Google),
    // não adianta insistir a cada abertura até dar o intervalo.
    await prefs.setString(_kUltimoPedido, agora.toIso8601String());
    await review.requestReview();
  } catch (_) {
    // silêncio — avaliação nunca pode atrapalhar o app
  }
}

// ==============================
// abrirPaginaParaAvaliar()
// Botão dos Créditos. Devolve false se nada abriu (pra UI avisar).
// ==============================

Future<bool> abrirPaginaParaAvaliar() async {
  if (_supported) {
    try {
      await InAppReview.instance.openStoreListing();
      return true;
    } catch (_) {
      // cai pro link web abaixo
    }
  }
  try {
    return await launchUrl(
      Uri.parse(_kPlayStoreUrl),
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}
