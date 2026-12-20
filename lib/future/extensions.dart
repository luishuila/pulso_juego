/// Extensiones futuras (sección 13 de la especificación).
/// NO implementadas todavía: solo se dejan los contratos preparados.
library;

/// Modos de juego previstos.
enum GameMode {
  /// Modo actual: un anillo, un punto.
  classic,

  /// "Dos anillos": cada mitad de la pantalla controla un punto.
  dualRing,

  /// Modo rítmico: zonas al compás de una canción.
  rhythm,
}

class LeaderboardEntry {
  final String player;
  final int score;
  final DateTime date;
  const LeaderboardEntry(this.player, this.score, this.date);
}

/// Tabla de puntajes en línea (backend previsto: Spring Boot + PostgreSQL).
/// Ej. POST /api/scores  {player, score}  ·  GET /api/scores/top?limit=50
abstract class LeaderboardService {
  Future<void> submit(String player, int score);
  Future<List<LeaderboardEntry>> top({int limit = 50});
}

/// Anuncio con recompensa: "ver anuncio para continuar desde tu puntaje".
/// Siempre opcional; nunca obligatorio para jugar.
abstract class RewardedAdService {
  Future<bool> isReady();

  /// Devuelve true si el jugador vio el anuncio completo.
  Future<bool> show();
}
