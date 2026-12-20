import 'dart:math';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../security/guard.dart';

/// Persistencia local, cifrada y firmada.
///
/// Todo el progreso se guarda en UN bloque (`pulso_save`) cifrado y con firma
/// HMAC-SHA256. Si alguien edita el archivo de preferencias, la firma no cuadra:
/// se detecta y el progreso vuelve a cero. Los valores importantes viven en
/// memoria como [Guarded] (enmascarados).
class Storage {
  static const kSave = 'pulso_save';
  static const kId = 'pulso_id';

  late SharedPreferences _p;
  late String _installId;

  final _best = Guarded(), _coins = Guarded(), _streak = Guarded();
  final _xp = Guarded(), _level = Guarded(1), _lives = Guarded(5);

  int get best => _best.value;
  set best(int v) => _best.value = v;
  int get coins => _coins.value;
  set coins(int v) => _coins.value = v;
  int get streakDay => _streak.value;
  set streakDay(int v) => _streak.value = v;
  int get xp => _xp.value;
  set xp(int v) => _xp.value = v;
  int get level => _level.value;
  set level(int v) => _level.value = v;
  int get lives => _lives.value;
  set lives(int v) => _lives.value = v;

  String lastLogin = '';
  String missionsJson = '';
  List<String> owned = [];
  Map<String, String> selected = {};
  bool soundOn = true;
  bool musicOn = true;
  bool vibrationOn = true;
  List<int> milestones = [];
  String missionsSeen = '';
  int livesTs = 0;

  /// Idioma elegido a mano ('' = automático, el del celular).
  String lang = '';

  /// Última hora vista (ms). Si el reloj aparece antes de esto, lo atrasaron.
  int lastSeen = 0;
  Map<String, int> stats = {'partidas': 0, 'perfectos': 0, 'dorados': 0};

  /// El reloj del teléfono se movió hacia atrás desde la última sesión.
  bool clockRolledBack = false;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    var id = _p.getString(kId);
    if (id == null || id.isEmpty) {
      id = base64UrlEncode(Security.randomBytes(18));
      await _p.setString(kId, id);
    }
    _installId = id;

    final sealed = _p.getString(kSave);
    if (sealed != null) {
      final plain = Security.open(sealed, _installId);
      if (plain == null) {
        Security.flag('guardado');
        _reset();
      } else {
        try {
          _fromJson(jsonDecode(plain));
        } catch (_) {
          Security.flag('guardado');
          _reset();
        }
      }
    } else {
      _migrateLegacy();
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    if (lastSeen > 0 && now < lastSeen - 2 * 60 * 1000) {
      clockRolledBack = true;
      livesTs = now; // se pierde el avance de recuperación de vidas
    }
  }

  void _reset() {
    best = 0;
    coins = 0;
    streakDay = 0;
    xp = 0;
    level = 1;
    lives = 5;
    lastLogin = '';
    missionsJson = '';
    owned = [];
    selected = {};
    milestones = [];
    livesTs = 0;
    stats = {'partidas': 0, 'perfectos': 0, 'dorados': 0};
  }

  Map<String, dynamic> _toJson() => {
        'v': 1,
        'best': best,
        'coins': coins,
        'streak': streakDay,
        'last': lastLogin,
        'missions': missionsJson,
        'seen': missionsSeen,
        'xp': xp,
        'level': level,
        'lives': lives,
        'livesTs': livesTs,
        'owned': owned,
        'sel': selected,
        'sound': soundOn,
        'music': musicOn,
        'vib': vibrationOn,
        'miles': milestones,
        'stats': stats,
        'seenAt': lastSeen,
        'lang': lang,
      };

  void _fromJson(Map<String, dynamic> j) {
    best = j['best'] ?? 0;
    coins = j['coins'] ?? 0;
    streakDay = j['streak'] ?? 0;
    lastLogin = j['last'] ?? '';
    missionsJson = j['missions'] ?? '';
    missionsSeen = j['seen'] ?? '';
    xp = j['xp'] ?? 0;
    level = j['level'] ?? 1;
    lives = j['lives'] ?? 5;
    livesTs = j['livesTs'] ?? 0;
    owned = List<String>.from(j['owned'] ?? const []);
    selected = Map<String, String>.from(j['sel'] ?? const {});
    soundOn = j['sound'] ?? true;
    musicOn = j['music'] ?? true;
    vibrationOn = j['vib'] ?? true;
    milestones = List<int>.from(j['miles'] ?? const []);
    stats = {...stats, ...Map<String, int>.from(j['stats'] ?? const {})};
    lastSeen = j['seenAt'] ?? 0;
    lang = j['lang'] ?? '';
  }

  /// Versiones anteriores guardaban en claro: se leen una vez y se borran.
  void _migrateLegacy() {
    if (!_p.containsKey('pulso_coins') && !_p.containsKey('pulso_best')) return;
    best = _p.getInt('pulso_best') ?? 0;
    coins = _p.getInt('pulso_coins') ?? 0;
    streakDay = _p.getInt('pulso_streak_day') ?? 0;
    lastLogin = _p.getString('pulso_last_login') ?? '';
    missionsJson = _p.getString('pulso_missions') ?? '';
    missionsSeen = _p.getString('pulso_missions_seen') ?? '';
    xp = _p.getInt('pulso_xp') ?? 0;
    level = _p.getInt('pulso_level') ?? 1;
    lives = _p.getInt('pulso_lives') ?? 5;
    livesTs = _p.getInt('pulso_lives_ts') ?? 0;
    owned = _p.getStringList('pulso_owned_skins') ?? [];
    soundOn = _p.getBool('pulso_sound_on') ?? true;
    musicOn = _p.getBool('pulso_music_on') ?? true;
    vibrationOn = _p.getBool('pulso_vibration_on') ?? true;
    milestones = (_p.getStringList('pulso_milestones') ?? []).map(int.parse).toList();
    try {
      selected = Map<String, String>.from(jsonDecode(_p.getString('pulso_selected_skin') ?? '{}'));
      stats = {...stats, ...Map<String, int>.from(jsonDecode(_p.getString('pulso_stats') ?? '{}'))};
    } catch (_) {}
    for (final k in _p.getKeys().toList()) {
      if (k != kId && k != kSave && k.startsWith('pulso_')) _p.remove(k);
    }
  }

  Future<void> save() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now > lastSeen) lastSeen = now;
    await _p.setString(kSave, Security.seal(jsonEncode(_toJson()), _installId));
  }
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// XP necesaria para pasar del nivel [level] al siguiente.
/// Nivel 1→2: 40 XP, 2→3: 50 XP… así se puede llegar al nivel 100.
int xpForLevel(int level) => min(30 + level * 10, 400); // tope: nunca se vuelve eterno
