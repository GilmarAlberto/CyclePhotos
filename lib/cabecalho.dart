import 'package:flutter/material.dart';

/// Logo + nome do app, no alto das telas.
class MarcaApp extends StatelessWidget {
  const MarcaApp({super.key, this.tamanho = 20, this.cor});
  final double tamanho;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(tamanho * 0.25),
          child: Image.asset('assets/icon.png',
              width: tamanho, height: tamanho, cacheWidth: 128),
        ),
        SizedBox(width: tamanho * 0.3),
        Flexible(
          child: Text(
            'CyclePhotos',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                fontSize: tamanho * 0.75,
                fontWeight: FontWeight.w600,
                color: cor),
          ),
        ),
      ],
    );
  }
}
