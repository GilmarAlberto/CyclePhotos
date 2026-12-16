import 'dart:async';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'album_page.dart';
import 'anuncios.dart';
import 'app_version.dart';
import 'avaliacao.dart';
import 'cabecalho.dart';
import 'dicas.dart';
import 'fale_conosco.dart';
import 'tamanho.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initAds(); // sem await: consentimento e SDK rodam em paralelo (ver anuncios.dart)
  runApp(const GaleriaApp());
}

class GaleriaApp extends StatelessWidget {
  const GaleriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CyclePhotos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.dark,
          useMaterial3: true),
      home: const InicioPage(),
    );
  }
}

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> with WidgetsBindingObserver {
  List<AssetPathEntity> _albuns = [];
  bool _negado = false;
  bool _limitado = false; // Android 14+: usuário liberou só algumas fotos
  bool _carregando = true;
  int _versao = 0;
  bool _lendo = false;
  Timer? _vigia;
  final _dicaAlbumKey = GlobalKey();
  final _dicaAjudaKey = GlobalKey();

  List<DicaPasso> _passosDasDicas() => [
        if (_albuns.isNotEmpty)
          DicaPasso(
            alvo: _dicaAlbumKey,
            titulo: 'Seus álbuns',
            texto: 'Toque num álbum para ver as fotos e os vídeos. Embaixo do '
                'nome aparece quantos itens ele tem e o espaço que ocupa.',
          ),
        DicaPasso(
          alvo: _dicaAjudaKey,
          titulo: 'Rever as dicas',
          texto: 'Quando quiser ver as dicas de novo, toque neste botão. Dentro '
              'do álbum ele explica a nuvem, o compartilhar e o apagar.',
        ),
      ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Depois da 1ª leitura, pede a avaliação da Play Store (só Android, só quem
    // já tem fotos no app; regras em avaliacao_politica.dart).
    _carregar().then((_) {
      if (mounted) {
        registrarAberturaEPedirAvaliacao(setupCompleto: _albuns.isNotEmpty);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vigia?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_negado) {
      _conferirPermissao();
    } else if (_limitado || _albuns.isEmpty) {
      // voltou das configurações ou do seletor de fotos: relê sem abrir diálogo
      _carregar(pedir: false);
    }
  }

  /// Enquanto o acesso está negado, confere (sem abrir diálogo) se o usuário
  /// acabou de permitir, no diálogo do sistema ou nas configurações.
  void _vigiarPermissao() {
    _vigia?.cancel();
    _vigia = Timer.periodic(
        const Duration(seconds: 1), (_) => _conferirPermissao());
  }

  Future<void> _conferirPermissao() async {
    if (_lendo || !mounted) return;
    final perm = await PhotoManager.getPermissionState(
        requestOption: const PermissionRequestOption());
    if (perm.hasAccess && mounted) {
      _vigia?.cancel();
      _carregar();
    }
  }

  Future<void> _carregar({bool pedir = true}) async {
    if (_lendo) return;
    _lendo = true;
    try {
      await _ler(pedir: pedir);
    } finally {
      _lendo = false;
    }
  }

  Future<void> _ler({bool pedir = true}) async {
    final perm = pedir
        ? await PhotoManager.requestPermissionExtend()
        : await PhotoManager.getPermissionState(
            requestOption: const PermissionRequestOption());
    if (!mounted) return;
    if (!perm.hasAccess) {
      setState(() {
        _negado = true;
        _carregando = false;
      });
      _vigiarPermissao();
      return;
    }
    final albuns = await PhotoManager.getAssetPathList(type: RequestType.common);
    if (!mounted) return;
    Tamanhos.esquecerAlbuns();
    setState(() {
      _versao++;
      _albuns = albuns;
      _negado = false;
      _limitado = perm == PermissionState.limited;
      _carregando = false;
    });
    unawaited(_reabrirAlbumDoEnvio());
    if (!mounted || _albuns.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        mostrarDicasUmaVez(context, kDicasInicio, _passosDasDicas());
      }
    });
  }

  /// O app foi fechado enquanto compartilhava: volta ao álbum em que estava.
  Future<void> _reabrirAlbumDoEnvio() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(kAlbumEmEnvio);
    if (id == null) return;
    await prefs.remove(kAlbumEmEnvio);
    final album = _albuns.where((a) => a.id == id).firstOrNull;
    if (album == null || !mounted) return;
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => AlbumPage(album: album)));
    _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const MarcaApp(tamanho: 30),
        actions: [
          IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Fale conosco e avaliação',
              onPressed: () => showFaleConoscoModal(context)),
          IconButton(
              key: _dicaAjudaKey,
              icon: const Icon(Icons.help_outline),
              tooltip: 'Dicas',
              onPressed: () => mostrarDicas(context, _passosDasDicas())),
        ],
      ),
      body: _corpo(),
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text('CyclePhotos v$kAppVersion',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ),
            bannerSlot(),
          ],
        ),
      ),
    );
  }

  Widget _corpo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_negado) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Precisamos de acesso às suas fotos e vídeos.'),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: _carregar, child: const Text('Permitir acesso')),
            TextButton(
                onPressed: PhotoManager.openSetting,
                child: const Text('Abrir configurações')),
          ],
        ),
      );
    }
    if (_albuns.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                  _limitado
                      ? 'Você liberou o acesso a algumas fotos, mas nenhuma foi escolhida.'
                      : 'Nenhuma foto ou vídeo encontrado.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ..._botoesDeAcesso(),
            ],
          ),
        ),
      );
    }
    final grade = GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12),
      itemCount: _albuns.length,
      itemBuilder: (_, i) {
        final cartao = _CartaoAlbum(
            key: ValueKey('${_albuns[i].id}-$_versao'),
            album: _albuns[i],
            aoVoltar: _carregar);
        return i == 0
            ? KeyedSubtree(key: _dicaAlbumKey, child: cartao)
            : cartao;
      },
    );
    if (!_limitado) return grade;
    return Column(
      children: [
        Material(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Column(
              children: [
                const Text(
                    'O CyclePhotos está vendo só as fotos que você escolheu. '
                    'Para liberar todas, toque em "Permitir acesso a todas" e '
                    'escolha Permissões > Fotos > Permitir tudo.',
                    textAlign: TextAlign.center),
                Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: _botoesDeAcesso(compacto: true)),
              ],
            ),
          ),
        ),
        Expanded(child: grade),
      ],
    );
  }

  /// Botões para escolher mais fotos (acesso parcial) ou liberar todas.
  List<Widget> _botoesDeAcesso({bool compacto = false}) {
    Future<void> escolher() async {
      if (_limitado) {
        await PhotoManager.presentLimited();
        _carregar(pedir: false);
      } else {
        _carregar();
      }
    }

    return [
      if (compacto)
        TextButton(onPressed: escolher, child: const Text('Escolher mais fotos'))
      else
        FilledButton(
            onPressed: escolher,
            child: Text(_limitado ? 'Escolher fotos' : 'Procurar de novo')),
      TextButton(
          onPressed: PhotoManager.openSetting,
          child: const Text('Permitir acesso a todas')),
    ];
  }
}

class _CartaoAlbum extends StatelessWidget {
  const _CartaoAlbum({super.key, required this.album, required this.aoVoltar});
  final AssetPathEntity album;
  final VoidCallback aoVoltar;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        await Navigator.push(context,
            MaterialPageRoute(builder: (_) => AlbumPage(album: album)));
        aoVoltar();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: FutureBuilder<List<AssetEntity>>(
                future: album.getAssetListRange(start: 0, end: 1),
                builder: (_, snap) {
                  final item = snap.data?.firstOrNull;
                  if (item == null) return const ColoredBox(color: Colors.black12);
                  // Preenche a célula inteira (corta as sobras): todas as capas ficam do mesmo tamanho.
                  return SizedBox.expand(
                      child: _Miniatura(item: item, tamanho: 400));
                },
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(nomeDoAlbum(album), maxLines: 1, overflow: TextOverflow.ellipsis),
          FutureBuilder<List<int>>(
            future: Future.wait([album.assetCountAsync, Tamanhos.doAlbum(album)]),
            builder: (_, snap) => Text(
                snap.hasData
                    ? '${textoItens(snap.data![0])} · ${formatarTamanho(snap.data![1])}'
                    : 'calculando…',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _Miniatura extends StatelessWidget {
  const _Miniatura({required this.item, required this.tamanho});
  final AssetEntity item;
  final int tamanho;

  @override
  Widget build(BuildContext context) {
    return AssetEntityImage(
      item,
      isOriginal: false,
      thumbnailSize: ThumbnailSize.square(tamanho),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
          color: Colors.black12,
          child: Center(child: Icon(Icons.image_not_supported_outlined))),
    );
  }
}
