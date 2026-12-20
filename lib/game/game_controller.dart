import 'dart:math';

import 'package:flutter/widgets.dart';

import '../meta/daily_reward.dart';
import '../meta/lives.dart';
import '../meta/missions.dart';
import '../meta/shop.dart';
import '../meta/storage.dart';
import '../meta/worlds.dart';
import '../security/guard.dart';
import '../theme/palette.dart';
import 'audio_engine.dart';
import 'haptics.dart';
import 'particles.dart';
import '../l10n/strings.dart';

enum GamePhase { menu, playing, replay, over }

/// Lógica, estado, puntaje y velocidad.
///
/// - `notifyListeners()` solo cuando cambia algo de la interfaz (fase, monedas…).
/// - `frame` notifica cada fotograma (lo escucha el pintor y el HUD).
class GameController extends ChangeNotifier {
  GameController(this.store, this.audio, this.haptics, this.missions);

  final Storage store;
  final AudioEngine audio;
  final Haptics haptics;
  final Missions missions;
  final fx = ParticleSystem();
  final frame = ValueNotifier<int>(0);
  final _rng = Random();
  final _clock = Stopwatch()..start();

  // ---------- Geometría ----------
  Size size = Size.zero;
  double safeTop = 0;
  bool reduceMotion = false;
  /// Radio del anillo. En celular (pantalla vertical) es más grande para que
  /// se vea y se toque cómodo; siempre deja espacio arriba y abajo para textos.
  double get R {
    final portrait = size.height > size.width * 1.3;
    final r = min(size.width, size.height) * (portrait ? 0.40 : 0.32);
    return min(r, size.height * 0.26);
  }

  /// Escala de grosores (trazo, punto) en proporción al tamaño del anillo.
  double get k => (R / 125).clamp(1.0, 1.5).toDouble();
  Offset get center => Offset(size.width / 2, size.height * 0.44);
  Offset pointAt(double a) => center + Offset(cos(a), sin(a)) * R;
  Offset get coinTarget => Offset(size.width - 40, safeTop + 30);

  // ---------- Estado núcleo ----------
  GamePhase phase = GamePhase.menu;
  double ang = -pi / 2;
  double spd = 0.9;
  double dir = 1;
  // Puntaje protegido en memoria (anti GameGuardian / Cheat Engine).
  final _score = Guarded();
  int get score => _score.value;
  set score(int v) => _score.value = v;
  int combo = 0;

  // Zona objetivo. `remaining` = distancia (en la dirección de giro) del punto al centro de la zona.
  double tgt = -pi / 2 + 1.6;
  double wid = 0.62;
  bool gold = false;
  double remaining = 1.6;

  double time = 0;
  double _lastTick = 0;

  // ---------- Juice ----------
  double shake = 0;
  double flash = 0;
  Color flashColor = Palette.white;
  double scorePulse = 0;
  double bgPulse = 0;
  double displayCoins = 0;

  // ---------- Partida actual ----------
  int runCoins = 0, runPerfects = 0, runGolds = 0, maxCombo = 0;
  final runBadges = <int>[];

  // ---------- Modo FIEBRE (combo >= 10): monedas x2, anillo arcoíris ----------
  static const feverCombo = 10;
  bool get fever => phase == GamePhase.playing && combo >= feverCombo;

  // ---------- Niveles ----------
  int runXp = 0;
  final levelUps = <int>[];

  // ---------- Fin de partida ----------
  bool nearMiss = false;
  bool newRecord = false;
  int prevBest = 0;
  List<Mission> completedMissions = [];
  int bonusCoins = 0;
  double overTime = 0;

  // Cámara lenta de los últimos 400 ms (efecto "casi").
  final _history = <(double, double)>[];
  double _failAt = 0;
  double replayT = 0;
  static const replayWindow = 0.4, replaySpeed = 0.3;

  // Música / sesión
  double _beat = 0;
  double sessionSeconds = 0;
  bool showBreak = false;
  bool _breakShown = false;

  // Skins activas
  String dotSkin = 'dot_pink', trailSkin = 'trail_classic', themeSkin = 'theme_neon';

  void init() {
    Lives.refresh(store, DateTime.now());
    refreshSkins();
    displayCoins = store.coins.toDouble();
    _menuZone();
  }

  void refreshSkins() {
    dotSkin = Shop.selectedId(store, SkinCategory.dot);
    trailSkin = Shop.selectedId(store, SkinCategory.trail);
    themeSkin = Shop.selectedId(store, SkinCategory.theme);
    final sound = Shop.selectedId(store, SkinCategory.sound);
    if (sound != audio.pack) audio.setPack(sound);
  }

  void _menuZone() {
    wid = 0.62;
    gold = false;
    tgt = ang + 1.6;
    remaining = 1.6;
  }

  /// Ángulo que se dibuja (en cámara lenta durante la repetición).
  double get displayAng {
    if (phase != GamePhase.replay || _history.isEmpty) return ang;
    final t = _failAt - replayWindow + replayT * replaySpeed;
    for (var i = _history.length - 1; i > 0; i--) {
      final (t0, a0) = _history[i - 1];
      final (t1, a1) = _history[i];
      if (t >= t0 && t <= t1) {
        var da = a1 - a0;
        if (da > pi) da -= 2 * pi;
        if (da < -pi) da += 2 * pi;
        return a0 + da * ((t - t0) / max(1e-6, t1 - t0));
      }
    }
    return _history.first.$2;
  }

  bool get gameplayVisible => phase != GamePhase.menu;

  // =====================================================================
  //  Bucle
  // =====================================================================

  void update(double rawDt) {
    final dt = rawDt.clamp(0.0, 0.05);
    time += dt;
    _lastTick = _clock.elapsedMicroseconds / 1e6;
    var fxScale = 1.0;

    switch (phase) {
      case GamePhase.menu:
        ang = (ang + 0.9 * dt) % (2 * pi);
        remaining -= 0.9 * dt;
        if (remaining < -1.2) {
          tgt = ang + 2.2;
          remaining = 2.2;
        }
      case GamePhase.playing:
        ang = (ang + spd * dir * dt) % (2 * pi);
        remaining -= spd * dt;
        _history.add((time, ang));
        if (_history.length > 90) _history.removeAt(0);
        if (remaining < -wid / 2) _fail(passed: true, missBy: 0);
        _music(dt);
      case GamePhase.replay:
        replayT += dt;
        fxScale = replaySpeed;
        if (replayT >= replayWindow / replaySpeed) {
          _failBurst();
          phase = GamePhase.over;
          _afterOver();
          notifyListeners();
        }
      case GamePhase.over:
        overTime += dt;
    }

    // Vidas: recalcular una vez por segundo.
    _livesClock += dt;
    if (_livesClock >= 1) {
      _livesClock = 0;
      final before = store.lives;
      Lives.refresh(store, DateTime.now());
      if (store.lives != before) {
        if (showNoLives && store.lives > 0) showNoLives = false;
        store.save();
        notifyListeners();
      }
    }

    if (phase != GamePhase.menu) {
      sessionSeconds += dt;
      if (!_breakShown && sessionSeconds >= 30 * 60 && phase != GamePhase.playing) {
        _breakShown = true;
        showBreak = true;
        notifyListeners();
      }
    }

    final f = dt * 60 * fxScale;
    shake *= pow(0.86, f);
    flash = max(0, flash - 0.05 * f);
    scorePulse = max(0, scorePulse - 0.08 * f);
    bgPulse = max(0, bgPulse - 0.04 * f);
    if (trailSkin == 'trail_sparks' && phase != GamePhase.over && _rng.nextDouble() < 0.7) {
      fx.spark(pointAt(displayAng), Palette.gold);
    }
    fx.update(f);
    final dc = store.coins - displayCoins;
    if (dc.abs() > 0.01) displayCoins += dc * min(1, dt * 6);
    frame.value++;
  }

  void _music(double dt) {
    final bpm = 90 + (spd - 2.1) / (6.2 - 2.1) * 50; // 90 → 140 BPM según la velocidad
    final prev = _beat;
    _beat += dt * bpm / 60;
    if (_beat.floor() != prev.floor()) audio.kick();
  }

  // =====================================================================
  //  Entrada
  // =====================================================================

  void tap() {
    if (showBreak || showNoLives || showAd || showCheatWarning || (showLevelUp && phase == GamePhase.over)) return;
    switch (phase) {
      case GamePhase.menu:
        start();
      case GamePhase.playing:
        _judge();
      case GamePhase.replay:
        break;
      case GamePhase.over:
        if (overTime >= 0.45) start(); // bloqueo de 450 ms contra reinicios accidentales
    }
  }

  void start() {
    // Cada partida gasta una vida. Sin vidas: aviso con cuenta regresiva y anuncio.
    if (!Lives.consume(store, DateTime.now())) {
      showNoLives = true;
      haptics.light();
      notifyListeners();
      return;
    }
    store.save();
    final today = dateKey(DateTime.now());
    if (missions.date != today) {
      missions.loadOrGenerate(store, DateTime.now());
    }
    phase = GamePhase.playing;
    ang = -pi / 2;
    spd = 2.1;
    dir = 1;
    score = 0;
    combo = 0;
    maxCombo = 0;
    runCoins = runPerfects = runGolds = 0;
    runBadges.clear();
    levelUps.clear();
    runXp = 0;
    completedMissions = [];
    bonusCoins = 0;
    _history.clear();
    _runStart = time;
    _coinsAtStart = store.coins;
    _beat = 0;
    _newZone();
    audio.kick();
    notifyListeners();
  }

  void _newZone() {
    final distancia = 1.2 + _rng.nextDouble() * 2.6;
    remaining = distancia;
    tgt = ang + distancia * dir;
    wid = max(0.16, 0.62 - score * 0.018);
    gold = score > 3 && _rng.nextDouble() < 0.14;
    if (gold) wid *= 0.7;
  }

  void _judge() {
    // El toque se evalúa en el instante exacto, no al principio del fotograma.
    final extra = (_clock.elapsedMicroseconds / 1e6 - _lastTick).clamp(0.0, 0.034);
    final rem = remaining - spd * extra;
    final d = rem.abs();
    if (d <= wid / 2) {
      _hit(perfect: d < wid * 0.14);
    } else {
      _fail(passed: false, missBy: d - wid / 2);
    }
  }

  void _hit({required bool perfect}) {
    final p = pointAt(ang);
    final wasGold = gold;
    combo++;
    score++;
    maxCombo = max(maxCombo, combo);
    final coins = (wasGold ? 3 : (perfect ? 1 : 0)) * (fever ? 2 : 1);
    store.coins += coins;
    runCoins += coins;
    spd = min(6.2, spd + 0.11 + (perfect ? 0.04 : 0));
    scorePulse = 1;
    bgPulse = 1;
    fx.wave(R, wasGold ? Palette.gold : (perfect ? Palette.white : Palette.cyan));

    if (wasGold) {
      runGolds++;
      store.stats['dorados'] = (store.stats['dorados'] ?? 0) + 1;
      fx.burst(p, 40, Palette.gold);
      fx.text(tr('fx_gold'), Palette.gold);
      fx.flyCoins(p, 3);
      _flashShake(0.2, 6, Palette.gold);
      audio.gold(combo);
      haptics.heavy();
    } else if (perfect) {
      runPerfects++;
      store.stats['perfectos'] = (store.stats['perfectos'] ?? 0) + 1;
      fx.burst(p, 40, Palette.white);
      fx.text(tr('fx_perfect'), Palette.white);
      fx.flyCoins(p, 1);
      _flashShake(0.35, 7, Palette.white);
      audio.perfect(combo);
      haptics.medium();
    } else {
      fx.burst(p, 18, Palette.cyan);
      _flashShake(0.12, 3, Palette.white);
      audio.hit(combo);
      haptics.light();
    }

    if (combo == feverCombo) {
      fx.text(tr('fx_fever'), Palette.pink, size: 30);
      fx.confetti(size, 60, const [Palette.pink, Palette.cyan, Palette.gold]);
      audio.celebrate();
      haptics.celebration();
      if (!reduceMotion) bgPulse = 1.6;
    } else if (combo % 5 == 0) {
      fx.text(tr('fx_combo', {'n': combo}), Palette.gold, size: 26);
      audio.comboBonus(combo);
      haptics.medium();
    }

    const milestones = [10, 25, 50, 100];
    if (milestones.contains(score) && !store.milestones.contains(score)) {
      store.milestones.add(score);
      runBadges.add(score);
      store.coins += score;
      bonusCoins += score;
      fx.text(tr('fx_badge', {'n': score}), Palette.gold, size: 26);
      fx.confetti(size, 90, const [Palette.gold, Palette.cyan, Palette.pink, Palette.white]);
      audio.celebrate();
      haptics.celebration();
    }

    dir = -dir; // invierte dirección (sorpresa)
    _newZone();
  }

  void _flashShake(double fl, double sh, Color c) {
    if (reduceMotion) return;
    flash = max(flash, fl);
    flashColor = c;
    shake = max(shake, sh);
  }

  void _fail({required bool passed, required double missBy}) {
    _failAt = time;
    nearMiss = passed || missBy < 0.12;
    audio.fail();
    haptics.fail();

    // Partida imposible = trampa. Tras un acierto la zona queda a >= 0.89 rad y
    // la velocidad máxima es 6.2 rad/s: no se puede acertar más de ~7 veces por
    // segundo. Si el puntaje o las monedas superan lo posible, no cuenta nada.
    final duration = time - _runStart;
    final impossible = score > duration * 8 + 2 || runCoins > score * 6 || Security.tampered;
    if (impossible) {
      Security.flag('partida');
      store.coins = _coinsAtStart;
      runCoins = 0;
      score = 0;
    }

    prevBest = store.best;
    newRecord = score > store.best;
    if (newRecord) store.best = score;
    store.stats['partidas'] = (store.stats['partidas'] ?? 0) + 1;

    completedMissions = missions.apply(RunResult(score, runPerfects, runGolds, maxCombo));
    for (final m in completedMissions) {
      store.coins += m.reward;
      bonusCoins += m.reward;
    }
    // Experiencia: siempre se gana algo, aunque la partida sea mala.
    runXp = 5 + score + runPerfects * 2 + runGolds * 5;
    store.xp += runXp;
    while (store.level < Worlds.maxLevel && store.xp >= xpForLevel(store.level)) {
      store.xp -= xpForLevel(store.level);
      store.level++;
      levelUps.add(store.level);
      final reward = 20 + store.level * 5;
      store.coins += reward;
      bonusCoins += reward;
    }
    if (store.level >= Worlds.maxLevel) store.xp = 0;
    if (levelUps.isNotEmpty) showLevelUp = true;

    missions.persist(store);
    store.save();

    if (nearMiss && !reduceMotion && _history.length > 3) {
      phase = GamePhase.replay;
      replayT = 0;
      if (!reduceMotion) flash = 0.2;
      flashColor = Palette.pink;
    } else {
      _failBurst();
      phase = GamePhase.over;
      _afterOver();
    }
    notifyListeners();
  }

  void _failBurst() {
    fx.burst(pointAt(displayAng), 50, Palette.pink);
    _flashShake(0.5, 14, Palette.pink);
  }

  void _afterOver() {
    overTime = 0;
    if (levelUps.isNotEmpty) {
      // Subida de nivel: celebración (más grande si se entra a un mundo nuevo).
      final newWorld = levelUps.any(Worlds.isNewWorld);
      fx.confetti(size, newWorld ? 200 : 110, [Worlds.of(store.level).ring, Palette.gold, Palette.pink, Palette.cyan]);
      Future.delayed(const Duration(milliseconds: 250), audio.fanfare);
      haptics.celebration();
      return;
    }
    if (newRecord && score > 0) {
      fx.confetti(size, 140, const [Palette.gold, Palette.gold, Palette.white, Palette.pink]);
      Future.delayed(const Duration(milliseconds: 250), audio.fanfare);
      haptics.celebration();
    } else if (completedMissions.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 250), audio.celebrate);
    }
  }

  void toMenu() {
    phase = GamePhase.menu;
    spd = 0.9;
    dir = 1;
    _menuZone();
    notifyListeners();
  }

  // =====================================================================
  //  Meta
  // =====================================================================

  /// Texto para compartir (lo que hace crecer el juego de boca en boca).
  String get shareText {
    final reto = tr(newRecord && score > 0 ? 'share_record' : (nearMiss ? 'share_almost' : 'share_normal'), {'n': score});
    return '$reto\n${tr('share_tail')}\n${tr('share_stats', {'l': store.level, 'b': store.best})}';
  }

  bool get dailyPending => DailyReward.pending(store, DateTime.now());

  // ---------- Subida de nivel (pantalla grande) ----------
  bool showLevelUp = false;

  /// Monedas ganadas por las subidas de nivel de esta partida.
  int get levelUpCoins => levelUps.fold(0, (a, l) => a + 20 + l * 5);

  void dismissLevelUp() {
    showLevelUp = false;
    overTime = 0.45; // se puede reintentar enseguida
    notifyListeners();
  }

  // ---------- Anti-trampas ----------
  double _runStart = 0;
  int _coinsAtStart = 0;

  /// Mostrar aviso de manipulación (una vez).
  bool get showCheatWarning => Security.tampered && !_cheatSeen;
  bool _cheatSeen = false;

  void dismissCheatWarning() {
    _cheatSeen = true;
    notifyListeners();
  }

  // ---------- Vidas y anuncio con recompensa ----------
  bool showNoLives = false;
  bool showAd = false;
  double _livesClock = 0;

  Duration? get timeToNextLife => Lives.timeToNext(store, DateTime.now());

  void closeNoLives() {
    showNoLives = false;
    notifyListeners();
  }

  void watchAd() {
    audio.click();
    showAd = true;
    notifyListeners();
  }

  /// El anuncio terminó completo: +1 vida.
  void adFinished({required bool completed}) {
    showAd = false;
    if (completed) {
      Lives.add(store, DateTime.now());
      showNoLives = false;
      audio.celebrate();
      haptics.medium();
      store.save();
    }
    notifyListeners();
  }

  void dismissBreak() {
    showBreak = false;
    notifyListeners();
  }

  void resetSession() => sessionSeconds = 0;

  void toggleSound() {
    store.soundOn = audio.soundOn = !store.soundOn;
    store.save();
    notifyListeners();
  }

  void toggleMusic() {
    store.musicOn = audio.musicOn = !store.musicOn;
    store.save();
    notifyListeners();
  }

  void toggleVibration() {
    store.vibrationOn = haptics.enabled = !store.vibrationOn;
    store.save();
    if (store.vibrationOn) haptics.medium();
    notifyListeners();
  }

  /// Idioma elegido ('' = automático, el del celular).
  void setLanguage(String code) {
    store.lang = code;
    L.apply(code);
    store.save();
    notifyListeners();
  }

  void changed() {
    refreshSkins();
    store.save();
    notifyListeners();
  }

  @override
  void dispose() {
    frame.dispose();
    super.dispose();
  }
}
