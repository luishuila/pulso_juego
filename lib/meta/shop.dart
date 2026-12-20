import 'dart:ui';

import 'storage.dart';
import '../l10n/strings.dart';

enum SkinCategory { dot, trail, theme, sound }

class Skin {
  final String id;
  final SkinCategory cat;
  final String name;

  /// 0 = gratis por defecto, -1 = solo como recompensa.
  final int price;
  final Color color;
  const Skin(this.id, this.cat, this.name, this.price, this.color);

  /// Nombre traducido al idioma actual.
  String get label => tr('skin_$id');
}

class Shop {
  static const skins = <Skin>[
    // Colores del punto
    Skin('dot_pink', SkinCategory.dot, 'Rosa', 0, Color(0xFFFF3D7F)),
    Skin('dot_lime', SkinCategory.dot, 'Verde lima', 50, Color(0xFFA6FF3D)),
    Skin('dot_violet', SkinCategory.dot, 'Violeta', 100, Color(0xFF9D5CFF)),
    Skin('dot_gold', SkinCategory.dot, 'Oro', 250, Color(0xFFFFD23F)),
    Skin('dot_rainbow', SkinCategory.dot, 'Arcoíris', 500, Color(0xFFFF8A3D)),
    Skin('dot_aurora', SkinCategory.dot, 'Aurora (racha 7 días)', -1, Color(0xFF6BFFE4)),
    // Estelas
    Skin('trail_classic', SkinCategory.trail, 'Clásica', 0, Color(0xFFFF3D7F)),
    Skin('trail_sparks', SkinCategory.trail, 'Chispas', 100, Color(0xFFFFD23F)),
    Skin('trail_fire', SkinCategory.trail, 'Fuego', 250, Color(0xFFFF6A2B)),
    Skin('trail_comet', SkinCategory.trail, 'Cometa', 500, Color(0xFF9FE8FF)),
    // Temas de fondo
    Skin('theme_neon', SkinCategory.theme, 'Neón', 0, Color(0xFF5B2BD9)),
    Skin('theme_ocean', SkinCategory.theme, 'Océano', 100, Color(0xFF1E6FD9)),
    Skin('theme_sunset', SkinCategory.theme, 'Atardecer', 250, Color(0xFFE0553A)),
    Skin('theme_galaxy', SkinCategory.theme, 'Galaxia', 500, Color(0xFF7A2BB8)),
    // Packs de sonido
    Skin('sound_synth', SkinCategory.sound, 'Sintetizador', 0, Color(0xFF29E3D6)),
    Skin('sound_piano', SkinCategory.sound, 'Piano', 50, Color(0xFFF4F1FF)),
    Skin('sound_marimba', SkinCategory.sound, 'Marimba', 250, Color(0xFFD9A05B)),
    Skin('sound_8bit', SkinCategory.sound, '8-bit', 500, Color(0xFF7CFF6B)),
  ];

  static const defaults = {
    SkinCategory.dot: 'dot_pink',
    SkinCategory.trail: 'trail_classic',
    SkinCategory.theme: 'theme_neon',
    SkinCategory.sound: 'sound_synth',
  };

  static Skin byId(String id) => skins.firstWhere((s) => s.id == id);

  static bool owns(Storage s, Skin k) => k.price == 0 || s.owned.contains(k.id);

  static String selectedId(Storage s, SkinCategory c) {
    final id = s.selected[c.name];
    if (id != null && skins.any((k) => k.id == id && owns(s, k))) return id;
    return defaults[c]!;
  }

  static bool buy(Storage s, Skin k) {
    if (owns(s, k) || k.price < 0 || s.coins < k.price) return false;
    s.coins -= k.price;
    s.owned.add(k.id);
    s.selected[k.cat.name] = k.id;
    return true;
  }

  static void select(Storage s, Skin k) {
    if (owns(s, k)) s.selected[k.cat.name] = k.id;
  }

  /// ¿Hay algo que se pueda comprar ya? (punto rojo de notificación)
  static bool affordable(Storage s) => skins.any((k) => k.price > 0 && !owns(s, k) && s.coins >= k.price);
}
