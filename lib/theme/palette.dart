
import 'package:flutter/widgets.dart';
import '../l10n/strings.dart';

/// Paleta neón de Pulso.
class Palette {
  static const bg = Color(0xFF0D0A1F);
  static const text = Color(0xFFF4F1FF);
  static const pink = Color(0xFFFF3D7F);
  static const cyan = Color(0xFF29E3D6);
  static const gold = Color(0xFFFFD23F);
  static const white = Color(0xFFFFFFFF);
}

/// Rubik (fuente variable incluida en assets/fonts, funciona sin internet).
TextStyle rubik(double size, {int weight = 500, Color color = Palette.text, double? letterSpacing, List<Shadow>? shadows}) {
  return TextStyle(
    fontFamily: 'Rubik',
    fontSize: size,
    fontWeight: FontWeight.values[(weight ~/ 100 - 1).clamp(0, 8)],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    // En árabe el espaciado entre letras rompe la escritura unida.
    letterSpacing: L.rtl ? null : letterSpacing,
    shadows: shadows,
  );
}

List<Shadow> glow(Color c, [double blur = 16]) => [Shadow(color: c.withValues(alpha: 0.8), blurRadius: blur)];
