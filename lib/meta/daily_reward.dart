import 'storage.dart';

/// Racha diaria: día 1 = 5, día 2 = 10 … día 6 = 30, día 7 = 50 + skin especial.
class DailyReward {
  static const specialSkin = 'dot_aurora';

  static int coinsForDay(int day) => day == 7 ? 50 : day * 5;

  /// Día de la racha que se cobraría hoy (1..7), o el actual si ya se cobró.
  static int dayToClaim(Storage s, DateTime now) {
    final today = dateKey(now);
    if (s.lastLogin == today) return s.streakDay;
    final yesterday = dateKey(now.subtract(const Duration(days: 1)));
    if (s.lastLogin == yesterday) return s.streakDay % 7 + 1;
    return 1; // se perdió la racha (o primera vez)
  }

  /// Pendiente solo si hoy es POSTERIOR al último cobro. Si el reloj se atrasó
  /// (hoy < último cobro), no se puede cobrar: evita el truco de cambiar la fecha.
  static bool pending(Storage s, DateTime now) =>
      s.lastLogin.isEmpty || dateKey(now).compareTo(s.lastLogin) > 0;

  /// Cobra la recompensa de hoy. Devuelve (monedas, skin o null).
  static (int, String?) claim(Storage s, DateTime now) {
    if (!pending(s, now)) return (0, null);
    final day = dayToClaim(s, now);
    s.streakDay = day;
    s.lastLogin = dateKey(now);
    final coins = coinsForDay(day);
    s.coins += coins;
    String? skin;
    if (day == 7 && !s.owned.contains(specialSkin)) {
      s.owned.add(specialSkin);
      skin = specialSkin;
    }
    return (coins, skin);
  }
}
