# CyclePhotos (protótipo)

Protótipo de galeria de fotos e vídeos para **Android**, feito com Flutter.

## O que já funciona
- **Anúncios**: um banner 320x50 no rodapé (lista de álbuns e dentro do álbum), com consentimento do Google (UMP)
- Pede permissão de acesso a fotos e vídeos (Android 13+ e versões anteriores)
- Lista os **álbuns** do aparelho, com capa e quantidade de itens
- Grade de miniaturas por álbum, com carregamento sob demanda (rolagem infinita)
- Visualizador: passar de uma foto para outra, zoom com pinça, reprodução de vídeo com barra de progresso, **enviar e apagar** o item aberto
- **Selecionar e apagar**: segurar uma foto liga a seleção, tocar marca ou desmarca, **Selecionar tudo** pega o álbum inteiro, a lixeira apaga depois de confirmar; a lista de álbuns se atualiza ao voltar
- **Enviar**: compartilha os itens marcados por WhatsApp, e-mail e outros apps
- **Tamanhos**: cada foto e vídeo mostra o tamanho; cada álbum mostra o total; ao selecionar, mostra o total dos marcados
- Tema claro e escuro automático

## Ainda não incluído (a combinar)
- Identidade visual própria
- Favoritos, pastas privadas
- Publicação na Play Store

## Como rodar
```
flutter pub get
flutter run
```
Para gerar o APK de teste: `flutter build apk --debug`

## Estado dos testes
Código analisado (`flutter analyze`, sem avisos), teste unitário da formatação de duração e compilação do APK de teste conferidos.
Ainda **não testado em aparelho físico**.

## Versão
A versão fica em `lib/app_version.dart` (`kAppVersion`) e no `version:` do `pubspec.yaml`. **Toda mudança em `lib/` sobe a versão nos dois lugares**, no mesmo commit. Versão atual: **0.3.10**.


## Anúncios (AdMob): ID de teste x ID real — REGRA DA CYCLEDEV (17/12/2026)

- **Build de TESTE** (teste fechado ou interno na Play): gerar SEMPRE com `--dart-define=ANUNCIO_TESTE=true`, que força o banner de teste do Google, mesmo em release. Ex.: `flutter build appbundle --release --dart-define=ANUNCIO_TESTE=true`. Assim testadores, o A31 e o celular do Gil veem anúncio de teste (como nos outros desenvolvedores) e ninguém gera clique real (clicar no próprio anúncio real pode suspender a conta do AdMob).
- **Build de PRODUÇÃO**: gerar SEM essa opção (`flutter build appbundle --release`), que usa o ID real. Produção sempre tem build próprio: **nunca promover para produção um .aab gerado para teste**.
- **Debug/profile**: sempre ID de teste (decidido por `kReleaseMode` no arquivo de anúncios).
- Conferir antes de enviar: `strings` no `libapp.so` do .aab. Build de produção só tem o ID real; build de teste só tem `ca-app-pub-3940256099942544/6300978111`.
