import 'package:flutter/material.dart';

enum AppPaleta {
  verde('Verde da casa', Color(0xFF233D32)),
  rosa('Rosa queimado', Color(0xFFA65F55)),
  azul('Azul acinzentado', Color(0xFF526B83)),
  cafe('Café', Color(0xFF785646));

  final String nome;
  final Color cor;
  const AppPaleta(this.nome, this.cor);
}
