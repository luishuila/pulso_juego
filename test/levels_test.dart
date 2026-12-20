import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulso/game/audio_engine.dart';
import 'package:pulso/game/game_controller.dart';
import 'package:pulso/game/haptics.dart';
import 'package:pulso/main.dart';
import 'package:pulso/meta/missions.dart';
import 'package:pulso/meta/storage.dart';
import 'package:pulso/meta/worlds.dart';
import 'package:pulso/l10n/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('100 niveles: 10 mundos de 10', () {
    expect(Worlds.of(1).index, 1);
    expect(Worlds.of(10).index, 1);
    expect(Worlds.of(11).index, 2);
    expect(Worlds.of(100).index, 10);
    expect(Worlds.isNewWorld(11), isTrue);
    expect(Worlds.isNewWorld(12), isFalse);
    expect(Worlds.ticks(1), 4);
    expect(Worlds.ticks(10), 22);
    // Cada nivel se ve distinto al anterior (marcas o mundo).
    for (var l = 2; l <= 100; l++) {
      expect(Worlds.ticks(l) != Worlds.ticks(l - 1) || Worlds.of(l) != Worlds.of(l - 1), isTrue);
    }
  });

  testWidgets('subir de nivel muestra la pantalla grande y se cierra', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    L.apply('es');

    final store = Storage();
    await tester.runAsync(store.load);
    store.level = 10;
    store.xp = xpForLevel(10) - 1; // a 1 XP de subir → entra al mundo 2
    store.lastLogin = dateKey(DateTime.now());
    final missions = Missions()..loadOrGenerate(store, DateTime.now());
    final c = GameController(store, AudioEngine(), Haptics()..enabled = false, missions)..init();

    await tester.pumpWidget(PulsoApp(c));
    c.start();
    c.tap();
    for (var i = 0; i < 100 && c.phase != GamePhase.over; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 1));
    expect(store.level, 11);
    expect(c.showLevelUp, isTrue);
    expect(find.text('¡NUEVO MUNDO!'), findsOneWidget);
    expect(find.text('OCÉANO'), findsOneWidget);
    await tester.tap(find.text('¡GENIAL!'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.showLevelUp, isFalse);
    await tester.pump(const Duration(seconds: 2)); // deja terminar la fanfarria
    await tester.pumpWidget(const SizedBox());
  });

}
