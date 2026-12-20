import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';

/// Escala pentatónica mayor: nunca suena mal. A mayor combo, nota más aguda.
const scale = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24];

double note(int i) {
  // La escala abarca 2 octavas (0..24). Se recorre sin repetir el 24 y cada vuelta suma
  // 24 semitonos: así la melodía siempre sube (con "+12" la nota 11 sonaba más grave que la 10).
  const n = 10;
  final octave = i ~/ n;
  final semi = scale[i % n] + 24 * octave;
  return 440 * pow(2, semi / 12 - 1).toDouble(); // base: La3 = 220 Hz
}

enum Wave { sine, triangle, square, saw }

/// Síntesis por código (sin archivos): se generan buffers WAV PCM 16-bit 44100 Hz
/// al arrancar y se precargan en pools de reproductores para latencia mínima.
class AudioEngine {
  static const _rate = 44100;
  static const _noteCount = 20;

  /// Ganancia maestra sobre la envolvente de la especificación (0.18–0.2),
  /// para que se oiga bien en altavoces de móvil.
  static const _master = 1.8;

  bool soundOn = true;
  bool musicOn = true;
  String pack = 'sound_synth';

  final Map<int, AudioPool> _notes = {};
  AudioPool? _fail;
  AudioPool? _kick;
  bool _ready = false;
  int _generation = 0;

  Future<void> init(String soundPack) async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (_) {}
    await setPack(soundPack);
  }

  Future<void> setPack(String soundPack) async {
    pack = soundPack;
    final gen = ++_generation;
    _ready = false;
    final old = [..._notes.values, ?_fail, ?_kick];
    _notes.clear();
    _fail = null;
    _kick = null;
    for (final p in old) {
      unawaited(p.dispose().catchError((_) {}));
    }
    try {
      _fail = await _pool(_failWav(), 2);
      _kick = await _pool(_kickWav(), 2);
      for (var i = 0; i < _noteCount; i++) {
        if (gen != _generation) return;
        _notes[i] = await _pool(_noteWav(note(i)), 3);
      }
      _ready = true;
    } catch (_) {
      // Sin audio disponible (p. ej. web sin interacción): el juego sigue.
    }
  }

  Future<AudioPool> _pool(Uint8List wav, int max) =>
      AudioPool.create(source: BytesSource(wav, mimeType: 'audio/wav'), maxPlayers: max);

  void _play(AudioPool? p, [double vol = 1]) {
    if (!soundOn || p == null) return;
    p.start(volume: vol).catchError((_) => () async {});
  }

  void _noteAt(int i, [double vol = 1]) => _play(_notes[i.clamp(0, _noteCount - 1)], vol);

  void _later(int ms, void Function() f) => Timer(Duration(milliseconds: ms), f);

  // ---------- Eventos ----------

  int _idx(int combo) => (combo - 1).clamp(0, 14); // tope para no volverse estridente

  void hit(int combo) => _noteAt(_idx(combo));

  void perfect(int combo) {
    _noteAt(_idx(combo));
    _later(60, () => _noteAt(_idx(combo) + 2)); // 2 grados más alta
  }

  void gold(int combo) {
    final b = _idx(combo);
    _noteAt(b);
    _later(55, () => _noteAt(b + 2));
    _later(110, () => _noteAt(b + 4));
  }

  void comboBonus(int combo) => _later(90, () => _noteAt(_idx(combo) + 5, 0.8));

  void fail() => _play(_fail);

  void fanfare() {
    const seq = [5, 7, 9, 10, 12];
    for (var i = 0; i < seq.length; i++) {
      _later(i * 95, () => _noteAt(seq[i]));
    }
  }

  void celebrate() {
    const seq = [7, 9, 12];
    for (var i = 0; i < seq.length; i++) {
      _later(i * 70, () => _noteAt(seq[i], 0.9));
    }
  }

  void click() => _noteAt(9, 0.5);

  /// "Tic" del contador de monedas: cada uno un poco más agudo.
  void tick(int i) => _noteAt(5 + i, 0.35);

  void kick() {
    if (musicOn && _ready) _kick?.start(volume: 0.55).catchError((_) => () async {});
  }

  // ---------- Síntesis ----------

  Uint8List _noteWav(double f) {
    switch (pack) {
      case 'sound_piano':
        return _render(0.32, (t, ph) {
          final s = sin(ph) + 0.45 * sin(2 * ph) + 0.2 * sin(3 * ph) + 0.08 * sin(4 * ph);
          return s / 1.5;
        }, f, 0.19);
      case 'sound_marimba':
        return _render(0.18, (t, ph) => (sin(ph) + 0.35 * sin(4 * ph) * exp(-t * 40)) / 1.2, f, 0.2);
      case 'sound_8bit':
        return _render(0.14, (t, ph) => _osc(Wave.square, ph) * 0.55, f, 0.18);
      default:
        return _render(0.14, (t, ph) => _osc(Wave.triangle, ph), f, 0.2);
    }
  }

  /// Dos tonos graves en diente de sierra: 160 Hz → 110 Hz.
  Uint8List _failWav() {
    final a = _samples(0.16, (t, ph) => _osc(Wave.saw, ph) * 0.6, 160, 0.2);
    final b = _samples(0.26, (t, ph) => _osc(Wave.saw, ph) * 0.6, 110, 0.2);
    return _wav(Float64List.fromList([...a, ...b]));
  }

  /// Bombo sintético: seno con barrido 120 → 45 Hz.
  Uint8List _kickWav() {
    final n = (_rate * 0.16).round();
    final out = Float64List(n);
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final t = i / _rate;
      final f = 45 + 75 * exp(-t * 30);
      ph += 2 * pi * f / _rate;
      out[i] = sin(ph) * 0.5 * exp(-t * 18);
    }
    return _wav(out);
  }

  double _osc(Wave w, double ph) {
    final x = (ph / (2 * pi)) % 1.0;
    return switch (w) {
      Wave.sine => sin(ph),
      Wave.triangle => 1 - 4 * (x - 0.5).abs(),
      Wave.square => x < 0.5 ? 1.0 : -1.0,
      Wave.saw => 2 * x - 1,
    };
  }

  Uint8List _render(double dur, double Function(double t, double ph) wave, double f, double vol) =>
      _wav(_samples(dur, wave, f, vol));

  /// Onda + envolvente exponencial de caída (vol → 0.001 en `dur`).
  Float64List _samples(double dur, double Function(double t, double ph) wave, double f, double vol) {
    final n = (_rate * dur).round();
    final out = Float64List(n);
    final k = log(0.001 / vol) / dur;
    for (var i = 0; i < n; i++) {
      final t = i / _rate;
      final attack = min(1.0, t / 0.003); // 3 ms para evitar "clic"
      out[i] = wave(t, 2 * pi * f * t) * vol * exp(k * t) * attack;
    }
    return out;
  }

  Uint8List _wav(Float64List s) {
    final data = s.length * 2;
    final b = ByteData(44 + data);
    void str(int o, String v) {
      for (var i = 0; i < v.length; i++) {
        b.setUint8(o + i, v.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    b.setUint32(4, 36 + data, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little); // PCM
    b.setUint16(22, 1, Endian.little); // mono
    b.setUint32(24, _rate, Endian.little);
    b.setUint32(28, _rate * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    str(36, 'data');
    b.setUint32(40, data, Endian.little);
    for (var i = 0; i < s.length; i++) {
      b.setInt16(44 + i * 2, (s[i] * _master).clamp(-1.0, 1.0) * 32767 ~/ 1, Endian.little);
    }
    return b.buffer.asUint8List();
  }
}
