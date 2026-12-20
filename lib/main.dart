import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'game/audio_engine.dart';
import 'game/game_controller.dart';
import 'game/game_painter.dart';
import 'game/haptics.dart';
import 'meta/missions.dart';
import 'meta/shop.dart';
import 'meta/storage.dart';
import 'theme/palette.dart';
import 'ui/game_over_overlay.dart';
import 'ui/hud.dart';
import 'ui/level_up.dart';
import 'ui/lives_ui.dart';
import 'ui/menu_overlay.dart';
import 'ui/sheets.dart';
import 'l10n/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final store = Storage();
  await store.load();
  L.apply(store.lang); // idioma del celular por defecto; si no lo tenemos, inglés
  final missions = Missions()..loadOrGenerate(store, DateTime.now());
  final audio = AudioEngine()
    ..soundOn = store.soundOn
    ..musicOn = store.musicOn;
  final haptics = Haptics()..enabled = store.vibrationOn;
  final controller = GameController(store, audio, haptics, missions)..init();
  // El audio se precarga en segundo plano; el juego arranca sin esperar.
  audio.init(Shop.selectedId(store, SkinCategory.sound));

  runApp(PulsoApp(controller));
}

class PulsoApp extends StatelessWidget {
  const PulsoApp(this.controller, {super.key});
  final GameController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _app(),
      );

  Widget _app() => MaterialApp(
        title: 'Pulso',
        locale: Locale(L.code),
        supportedLocales: [for (final c in L.codes) Locale(c)],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: Palette.bg,
          fontFamily: 'Rubik',
          colorScheme: const ColorScheme.dark(primary: Palette.cyan, secondary: Palette.pink, surface: Palette.bg),
        ),
        home: GameScreen(controller),
      );
}

class GameScreen extends StatefulWidget {
  const GameScreen(this.c, {super.key});
  final GameController c;
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  DateTime? _pausedAt;
  late final GamePainter _painter = GamePainter(widget.c);

  GameController get c => widget.c;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker((elapsed) {
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      c.update(dt);
    })
      ..start();
    // Al abrir: si hay recompensa diaria pendiente, mostrarla (anticipación).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (c.dailyPending && mounted) showDaily(context, c);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      _pausedAt ??= DateTime.now();
      c.missions.persist(c.store);
      c.store.save();
    } else if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      if (_pausedAt != null && DateTime.now().difference(_pausedAt!).inMinutes >= 5) c.resetSession();
      _pausedAt = null;
      _last = Duration.zero;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Respeta "reducir movimiento" del sistema.
    c.reduceMotion = MediaQuery.disableAnimationsOf(context);
    c.safeTop = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: Palette.bg,
      body: LayoutBuilder(builder: (context, box) {
        // Igual en todos los dispositivos:
        // - Pantallas anchas (tablet, computadora): columna centrada con forma de celular.
        // - Textos escalados según el alto, para que nada se encime en celulares bajitos.
        final h = box.maxHeight;
        final w = math.min(box.maxWidth, h * 0.6);
        final scale = (h / 820).clamp(0.72, 1.3);
        final mq = MediaQuery.of(context);
        return Stack(children: [
          // Tocar fuera de la columna también cuenta como toque.
          Positioned.fill(
            child: Listener(behavior: HitTestBehavior.opaque, onPointerDown: (_) => c.tap()),
          ),
          Center(
            child: SizedBox(
              width: w,
              height: h,
              child: MediaQuery(
                data: mq.copyWith(size: Size(w, h), textScaler: TextScaler.linear(scale)),
                child: ClipRect(child: _game()),
              ),
            ),
          ),
        ]);
      }),
    );
  }

  Widget _game() => Stack(fit: StackFit.expand, children: [
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => c.tap(), // el toque se registra al instante (pointer down)
            child: RepaintBoundary(child: CustomPaint(painter: _painter, size: Size.infinite)),
          ),
        ),
        ListenableBuilder(
          listenable: c,
          builder: (context, _) => Stack(fit: StackFit.expand, children: [
            if (c.phase == GamePhase.playing || c.phase == GamePhase.replay)
              Positioned(top: 0, left: 0, right: 0, child: Hud(c)),
            if (c.phase == GamePhase.menu) Positioned.fill(child: MenuOverlay(c)),
            if (c.phase == GamePhase.over) Positioned.fill(child: GameOverOverlay(c)),
            if (c.showBreak) Positioned.fill(child: BreakReminder(c)),
            if (c.showNoLives && !c.showAd) Positioned.fill(child: NoLivesOverlay(c)),
            if (c.showAd) Positioned.fill(child: AdOverlay(c)),
            if (c.showLevelUp && c.phase == GamePhase.over) Positioned.fill(child: LevelUpOverlay(c)),
            if (c.showCheatWarning) Positioned.fill(child: CheatWarning(c)),
          ]),
        ),
      ]);
}
