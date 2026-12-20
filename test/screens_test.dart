import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/game/audio_engine.dart';
import 'package:pulso/game/game_controller.dart';
import 'package:pulso/game/haptics.dart';
import 'package:pulso/l10n/strings.dart';
import 'package:pulso/main.dart';
import 'package:pulso/meta/missions.dart';
import 'package:pulso/meta/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// El menú y el fin de partida deben caber (sin desbordes) en cualquier
/// pantalla y en cualquier idioma.
void main() {
  Future<void> check(WidgetTester tester, Size size, String lang) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final store = Storage();
    await tester.runAsync(store.load);
    store.lang = lang;
    L.apply(lang);
    final missions = Missions()..loadOrGenerate(store, DateTime.now());
    final c = GameController(store, AudioEngine(), Haptics()..enabled = false, missions)..init();
    store.lastLogin = dateKey(DateTime.now()); // sin panel del premio diario

    await tester.pumpWidget(PulsoApp(c));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('PULSO'), findsOneWidget);
    expect(find.text(tr('tap_start')), findsOneWidget);

    // Jugar y perder para ver la pantalla de fin de partida.
    c.start();
    c.tap();
    for (var i = 0; i < 100 && c.phase != GamePhase.over; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(c.phase, GamePhase.over);
    expect(find.text(tr('challenge')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  }

  const sizes = {
    'celular pequeño': Size(320, 568),
    'celular normal': Size(393, 852),
    'celular grande': Size(430, 932),
    'tablet': Size(820, 1180),
    'computadora': Size(1920, 1080),
    'computadora baja': Size(1366, 600),
  };
  for (final e in sizes.entries) {
    testWidgets('se ve bien en ${e.key} ${e.value}', (t) => check(t, e.value, 'es'));
  }

  // Todos los idiomas en el celular más pequeño (el caso más difícil).
  for (final lang in L.codes) {
    testWidgets('idioma $lang cabe en celular pequeño', (t) => check(t, const Size(320, 568), lang));
  }

  test('cada texto tiene sus 11 traducciones', () {
    expect(missingTranslations, isEmpty);
  });

  test('idioma no soportado → inglés', () {
    L.apply('xx');
    expect(L.codes.contains(L.code), isTrue);
    L.apply('ja');
    expect(L.code, 'ja');
    expect(tr('fx_perfect'), 'パーフェクト！');
    L.apply('es');
  });
}
