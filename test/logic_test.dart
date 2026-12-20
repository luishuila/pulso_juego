import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/game/audio_engine.dart';
import 'package:pulso/meta/daily_reward.dart';
import 'package:pulso/meta/lives.dart';
import 'package:pulso/meta/missions.dart';
import 'package:pulso/meta/shop.dart';
import 'package:pulso/meta/storage.dart';
import 'package:pulso/security/guard.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('escala pentatónica: base La3 = 220 Hz, sube por octavas', () {
    expect(note(0), closeTo(220, 0.01));
    expect(note(5), closeTo(440, 0.01));
    expect(note(10), closeTo(880, 0.01));
    for (var i = 1; i < 20; i++) {
      expect(note(i), greaterThan(note(i - 1)));
    }
  });

  test('racha diaria: sube, llega a 7 con skin y se reinicia si falta un día', () async {
    final s = Storage();
    await s.load();
    var d = DateTime(2026, 1, 1);
    for (var i = 1; i <= 7; i++) {
      expect(DailyReward.pending(s, d), isTrue);
      final (coins, skin) = DailyReward.claim(s, d);
      expect(coins, i == 7 ? 50 : i * 5);
      expect(skin, i == 7 ? DailyReward.specialSkin : null);
      expect(DailyReward.pending(s, d), isFalse);
      d = d.add(const Duration(days: 1));
    }
    expect(DailyReward.dayToClaim(s, d), 1); // tras el día 7 vuelve a empezar
    expect(DailyReward.dayToClaim(s, d.add(const Duration(days: 2))), 1); // faltó un día
  });

  test('misiones: 3 al día, se completan con una partida', () async {
    final s = Storage();
    await s.load();
    final m = Missions()..loadOrGenerate(s, DateTime(2026, 3, 3));
    expect(m.list.length, 3);
    final done = m.apply(const RunResult(100, 10, 10, 50));
    expect(done.length, 3);
    expect(m.doneCount, 3);
    m.persist(s);
    // Persistencia: se recuperan iguales el mismo día
    final again = Missions()..loadOrGenerate(s, DateTime(2026, 3, 3));
    expect(again.doneCount, 3);
  });

  test('tienda: comprar descuenta monedas y equipa', () async {
    final s = Storage();
    await s.load();
    final lime = Shop.byId('dot_lime');
    expect(Shop.buy(s, lime), isFalse);
    s.coins = 60;
    expect(Shop.buy(s, lime), isTrue);
    expect(s.coins, 10);
    expect(Shop.selectedId(s, SkinCategory.dot), 'dot_lime');
    expect(Shop.buy(s, Shop.byId('dot_aurora')), isFalse); // solo por racha
  });

  test('vidas: se gastan y se recupera 1 cada 5 minutos', () async {
    final s = Storage();
    await s.load();
    final t0 = DateTime(2026, 5, 5, 10);
    for (var i = 0; i < Lives.max; i++) {
      expect(Lives.consume(s, t0), isTrue);
    }
    expect(Lives.consume(s, t0), isFalse);
    expect(Lives.timeToNext(s, t0), const Duration(minutes: 5));
    Lives.refresh(s, t0.add(const Duration(minutes: 4, seconds: 59)));
    expect(s.lives, 0);
    Lives.refresh(s, t0.add(const Duration(minutes: 11)));
    expect(s.lives, 2);
    expect(Lives.timeToNext(s, t0.add(const Duration(minutes: 11))), const Duration(minutes: 4));
    Lives.refresh(s, t0.add(const Duration(hours: 3)));
    expect(s.lives, Lives.max);
    expect(Lives.timeToNext(s, t0.add(const Duration(hours: 3))), isNull);
  });

  test('seguridad: guardado cifrado detecta modificaciones', () {
    const id = 'instalacion-prueba';
    final sealed = Security.seal('{"coins":10}', id);
    expect(sealed.contains('coins'), isFalse); // no se ve en claro
    expect(Security.open(sealed, id), '{"coins":10}');
    // Cambiar un solo byte rompe la firma
    final bytes = base64Decode(sealed);
    bytes[20] ^= 1;
    expect(Security.open(base64Encode(bytes), id), isNull);
    // Copiar el guardado a otra instalación tampoco sirve
    expect(Security.open(sealed, 'otro-telefono'), isNull);
  });

  test('seguridad: guardado manipulado reinicia el progreso', () async {
    SharedPreferences.setMockInitialValues({'pulso_id': 'x', 'pulso_save': 'AAAAbasura'});
    Security.tampered = false;
    final s = Storage();
    await s.load();
    expect(Security.tampered, isTrue);
    expect(s.coins, 0);
    Security.tampered = false;
  });

  test('seguridad: guardar y cargar conserva el progreso', () async {
    final s = Storage();
    await s.load();
    s.coins = 1234;
    s.best = 77;
    await s.save();
    final s2 = Storage();
    await s2.load();
    expect(s2.coins, 1234);
    expect(s2.best, 77);
  });

  test('seguridad: entero protegido', () {
    final g = Guarded(500);
    expect(g.value, 500);
    g.value = 42;
    expect(g.value, 42);
  });
}
