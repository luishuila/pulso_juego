import 'package:flutter/painting.dart';

import '../l10n/strings.dart';

/// 100 niveles = 10 mundos de 10 niveles. Cada mundo cambia el fondo y el
/// color del aro; cada nivel dentro del mundo añade marcas al aro y mueve el
/// tono, para que subir de nivel siempre se note.
class World {
  final int index; // 1..10
  final double hue; // tono del fondo
  final double sat;
  final double light;
  final Color ring; // color del aro
  final bool stars;
  final bool rainbow;
  const World(this.index, this.hue, this.ring, {this.sat = 0.8, this.light = 0.35, this.stars = false, this.rainbow = false});

  String get name => tr('world_$index');
}

class Worlds {
  /// Tope interno (no se muestra). En la práctica, niveles infinitos.
  static const maxLevel = 9999;
  static const perWorld = 10;

  static const all = [
    World(1, 250, Color(0xFFF4F1FF)), // Neón
    World(2, 198, Color(0xFF29E3D6)), // Océano
    World(3, 130, Color(0xFFA6FF3D), light: 0.30), // Selva
    World(4, 22, Color(0xFFFFD23F), light: 0.36), // Atardecer
    World(5, 2, Color(0xFFFF6A2B), light: 0.30), // Volcán
    World(6, 190, Color(0xFFD8F6FF), sat: 0.55, light: 0.40), // Hielo
    World(7, 272, Color(0xFFB98CFF), light: 0.24, stars: true), // Galaxia
    World(8, 160, Color(0xFF6BFFE4), light: 0.28, stars: true), // Aurora
    World(9, 45, Color(0xFFFFE27A), light: 0.30), // Dorado
    World(10, 0, Color(0xFFFFFFFF), light: 0.32, stars: true, rainbow: true), // Leyenda
  ];

  /// Mundo del nivel. Los 10 mundos se repiten cada 100 niveles, pero cada
  /// vuelta cambia de tono y de color de aro: nunca se ve igual y el jugador
  /// no percibe un final. Se calcula al vuelo (no pesa nada).
  static World of(int level) {
    final l = level.clamp(1, maxLevel) - 1;
    final base = all[(l ~/ perWorld) % all.length];
    final cycle = l ~/ (perWorld * all.length);
    if (cycle == 0) return base;
    final shift = cycle * 37.0;
    final ring = HSVColor.fromColor(base.ring);
    return World(
      base.index,
      (base.hue + shift) % 360,
      ring.saturation < 0.1 ? base.ring : ring.withHue((ring.hue + shift) % 360).toColor(),
      sat: base.sat,
      light: base.light,
      stars: base.stars || cycle.isOdd,
      rainbow: base.rainbow,
    );
  }

  /// Posición del nivel dentro de su mundo (1..10).
  static int step(int level) => (level.clamp(1, maxLevel) - 1) % perWorld + 1;

  /// ¿Al pasar a [level] se entra a un mundo nuevo?
  static bool isNewWorld(int level) => level > 1 && step(level) == 1;

  /// Marcas brillantes alrededor del aro: más cuanto más avanzas en el mundo.
  static int ticks(int level) => 4 + (step(level) - 1) * 2;
}
