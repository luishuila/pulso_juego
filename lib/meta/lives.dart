import 'storage.dart';

/// Sistema de vidas: 5 como máximo, cada partida gasta 1 y se recupera
/// 1 cada 5 minutos (también con la app cerrada: se guarda la hora).
class Lives {
  static const max = 5;
  static const regen = Duration(minutes: 5);

  /// Recalcula las vidas recuperadas desde la última vez.
  static void refresh(Storage s, DateTime now) {
    final nowMs = now.millisecondsSinceEpoch;
    if (s.lives >= max || s.livesTs == 0) {
      s.livesTs = nowMs;
      return;
    }
    final elapsed = nowMs - s.livesTs;
    if (elapsed < 0) {
      s.livesTs = nowMs; // el reloj del teléfono se atrasó
      return;
    }
    final gained = elapsed ~/ regen.inMilliseconds;
    if (gained <= 0) return;
    s.lives = (s.lives + gained).clamp(0, max);
    s.livesTs = s.lives >= max ? nowMs : s.livesTs + gained * regen.inMilliseconds;
  }

  /// Gasta una vida. Devuelve false si no había.
  static bool consume(Storage s, DateTime now) {
    refresh(s, now);
    if (s.lives <= 0) return false;
    if (s.lives >= max) s.livesTs = now.millisecondsSinceEpoch; // arranca el reloj
    s.lives--;
    return true;
  }

  static void add(Storage s, DateTime now, [int n = 1]) {
    refresh(s, now);
    s.lives = (s.lives + n).clamp(0, max);
    if (s.lives >= max) s.livesTs = now.millisecondsSinceEpoch;
  }

  /// Tiempo hasta la próxima vida (null si están llenas).
  static Duration? timeToNext(Storage s, DateTime now) {
    if (s.lives >= max) return null;
    final left = s.livesTs + regen.inMilliseconds - now.millisecondsSinceEpoch;
    return Duration(milliseconds: left.clamp(0, regen.inMilliseconds));
  }

  static String format(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
