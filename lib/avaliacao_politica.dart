// ==============================
// CyclePhotos — Política do pedido de avaliação — v1.16.0
//
// Decide SE o app deve pedir a avaliação da Play Store nesta abertura.
// Puro Dart (sem Flutter, sem storage) pra ser testável — quem lê/grava os
// contadores e chama a API do Google é o lib/data/review.dart.
//
// Regra: só pede pra quem já viu valor no app — setup completo, instalado
// há pelo menos [kReviewMinDias] dias e aberto pelo menos [kReviewMinAberturas]
// vezes — e no máximo uma vez a cada [kReviewIntervaloDias] dias. O próprio
// Google ainda limita quantas vezes a janela aparece de verdade (quota da
// In-App Review API), então isto é só o "quando faz sentido tentar".
//
// Política da Play: a janela tem que aparecer igual pra todo mundo — nada de
// perguntar "gostou?" antes e mandar só quem disse sim, nem pedir 5 estrelas.
// ==============================

const int kReviewMinDias = 7;
const int kReviewMinAberturas = 5;
const int kReviewIntervaloDias = 60;

/// `true` quando vale tentar abrir a janela de avaliação agora.
///
/// - [primeiraAbertura]: quando o app foi aberto pela 1ª vez (null = nunca
///   registrado, trata como "agora" → ainda não deu os dias mínimos).
/// - [aberturas]: quantas vezes o app já foi aberto, contando esta.
/// - [ultimoPedido]: quando a janela foi pedida pela última vez (null = nunca).
bool deveTentarPedirAvaliacao({
  required DateTime agora,
  required DateTime? primeiraAbertura,
  required int aberturas,
  required DateTime? ultimoPedido,
  required bool setupCompleto,
}) {
  if (!setupCompleto) return false;
  if (primeiraAbertura == null) return false;
  if (aberturas < kReviewMinAberturas) return false;
  if (agora.difference(primeiraAbertura).inDays < kReviewMinDias) return false;
  if (ultimoPedido != null &&
      agora.difference(ultimoPedido).inDays < kReviewIntervaloDias) {
    return false;
  }
  return true;
}
