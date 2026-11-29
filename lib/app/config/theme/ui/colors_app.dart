import 'package:flutter/material.dart';

class ColorsApp {
  static ColorsApp? _instance;

  ColorsApp._();
  static ColorsApp get instance {
    _instance ??= ColorsApp._();
    return _instance!;
  }

  Color get primary => const Color(0xFF6B7A8F); // Azul acinzentado suave
  Color get secondary => const Color(0xFF7A9D8E); // Verde suave dessaturado
  Color get terciary => const Color(0xFFF2EFEA); // Creme neutro
}

extension ColorsAppExceptions on BuildContext {
  ColorsApp get colors => ColorsApp.instance;
}
