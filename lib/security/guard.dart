import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Capa anti-trampas.
///
/// Un juego sin servidor nunca es 100 % inhackeable (el teléfono es del jugador),
/// pero esto bloquea lo habitual: editar el guardado, buscar/cambiar valores en
/// memoria (GameGuardian, Cheat Engine) y manipular el reloj.
class Security {
  static final _rng = Random.secure();

  /// Se detectó una manipulación (memoria, guardado o partida imposible).
  static bool tampered = false;

  /// Qué se detectó (para el aviso).
  static String reason = '';

  static void flag(String why) {
    tampered = true;
    if (reason.isEmpty) reason = why;
  }

  // 0x7fffffff (no `1 << 32`): en web los desplazamientos son de 32 bits y darían 0.
  static int randomInt() => _rng.nextInt(0x7fffffff);

  static List<int> randomBytes(int n) => List.generate(n, (_) => _rng.nextInt(256));

  // La clave no aparece como texto en el binario: se arma en tiempo de ejecución
  // a partir de piezas y se mezcla con el identificador de esta instalación.
  static const _a = [0x50, 0x75, 0x6c, 0x73, 0x6f, 0x2d, 0x9e, 0x31];
  static const _b = [0x7a, 0xc4, 0x11, 0x5d, 0xe8, 0x02, 0x6b, 0xf3];
  static const _c = [0x3c, 0x88, 0xa1, 0x47, 0x19, 0xd6, 0x2e, 0x95];

  static List<int> _key(String installId) {
    final parts = <int>[];
    for (var i = 0; i < _a.length; i++) {
      parts
        ..add(_a[i] ^ _c[i])
        ..add(_b[i] ^ (i * 37 & 0xff));
    }
    return sha256.convert([...parts, ...utf8.encode(installId), ..._c.reversed]).bytes;
  }

  /// Cifra y firma: base64( nonce(16) | cifrado | HMAC-SHA256(32) ).
  static String seal(String plain, String installId) {
    final key = _key(installId);
    final nonce = randomBytes(16);
    final data = utf8.encode(plain);
    final cipher = _xor(data, key, nonce);
    final mac = Hmac(sha256, key).convert([...nonce, ...cipher]).bytes;
    return base64Encode([...nonce, ...cipher, ...mac]);
  }

  /// Verifica la firma y descifra. Devuelve null si fue modificado.
  static String? open(String sealed, String installId) {
    try {
      final raw = base64Decode(sealed);
      if (raw.length < 48) return null;
      final key = _key(installId);
      final nonce = raw.sublist(0, 16);
      final cipher = raw.sublist(16, raw.length - 32);
      final mac = raw.sublist(raw.length - 32);
      final expected = Hmac(sha256, key).convert([...nonce, ...cipher]).bytes;
      var diff = 0;
      for (var i = 0; i < 32; i++) {
        diff |= mac[i] ^ expected[i]; // comparación en tiempo constante
      }
      if (diff != 0) return null;
      return utf8.decode(_xor(cipher, key, nonce));
    } catch (_) {
      return null;
    }
  }

  /// Flujo de cifrado: SHA-256(clave | nonce | contador) en bloques.
  static Uint8List _xor(List<int> data, List<int> key, List<int> nonce) {
    final out = Uint8List(data.length);
    var block = <int>[];
    for (var i = 0; i < data.length; i++) {
      if (i % 32 == 0) {
        final ctr = i ~/ 32;
        block = sha256.convert([...key, ...nonce, ctr & 0xff, (ctr >> 8) & 0xff, (ctr >> 16) & 0xff]).bytes;
      }
      out[i] = data[i] ^ block[i % 32];
    }
    return out;
  }
}

/// Entero protegido en memoria: nunca se guarda tal cual (se enmascara con una
/// clave aleatoria que cambia en cada escritura) y lleva una suma de control.
/// Los buscadores de memoria no encuentran el valor, y si alguien lo altera
/// se detecta.
class Guarded {
  Guarded([int v = 0]) {
    value = v;
  }

  int _mask = 0, _enc = 0, _chk = 0;

  static int _sum(int enc, int mask) => ((enc * 31) ^ (mask * 17) ^ 0x5A5A5A5A) & 0x7fffffff;

  int get value {
    if (_sum(_enc, _mask) != _chk) {
      Security.flag('memoria');
      return 0;
    }
    return _enc ^ _mask;
  }

  set value(int v) {
    _mask = Security.randomInt();
    _enc = v ^ _mask;
    _chk = _sum(_enc, _mask);
  }
}
