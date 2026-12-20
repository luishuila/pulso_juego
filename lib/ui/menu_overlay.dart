import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../meta/shop.dart';
import '../theme/palette.dart';
import 'game_over_overlay.dart';
import 'hud.dart';
import 'lives_ui.dart';
import 'sheets.dart';
import 'shop_screen.dart';
import '../l10n/strings.dart';

/// Menú sobre el juego en vivo: el punto ya gira detrás e invita a tocar.
class MenuOverlay extends StatelessWidget {
  const MenuOverlay(this.c, {super.key});
  final GameController c;

  @override
  Widget build(BuildContext context) {
    final s = c.store;
    final h = MediaQuery.sizeOf(context).height;
    return SafeArea(
      child: Stack(children: [
        // Arriba: récord (izq.) y monedas (der.) + ajustes
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IgnorePointer(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('record'), style: rubik(12, weight: 800, color: Palette.text.withValues(alpha: 0.55), letterSpacing: 2)),
                Text('${s.best}', style: rubik(26, weight: 800, shadows: glow(Palette.text, 10))),
                const SizedBox(height: 6),
                LivesCounter(c),
              ]),
            ),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              IgnorePointer(child: CoinCounter(c)),
              const SizedBox(height: 8),
              Row(mainAxisSize: MainAxisSize.min, children: [
                _Toggle(s.soundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, s.soundOn, c.toggleSound, tr('sfx')),
                _Toggle(s.musicOn ? Icons.music_note_rounded : Icons.music_off_rounded, s.musicOn, c.toggleMusic, tr('music')),
                _Toggle(Icons.vibration_rounded, s.vibrationOn, c.toggleVibration, tr('vibration')),
                _Toggle(Icons.language_rounded, true, () => showLanguages(context, c), tr('language')),
              ]),
            ]),
          ]),
        ),

        // Título
        Positioned(
          left: 0,
          right: 0,
          top: h * 0.07,
          child: IgnorePointer(
            child: Column(children: [
              const _PulseTitle(),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(tr('subtitle'),
                    textAlign: TextAlign.center, style: rubik(15, color: Palette.text.withValues(alpha: 0.75))),
              ),
            ]),
          ),
        ),

        // Toca para empezar + misión diaria + botones
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              IgnorePointer(child: Blink(text: tr('tap_start'))),
              const SizedBox(height: 22),
              IgnorePointer(child: LevelBar(c)),
              const SizedBox(height: 14),
              IgnorePointer(child: _MissionBar(c)),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                _MenuButton(Icons.storefront_rounded, tr('shop'), Shop.affordable(s), () async {
                  c.audio.click();
                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShopScreen(c)));
                  c.changed();
                }),
                _MenuButton(Icons.flag_rounded, tr('missions'), c.missions.list.any((m) => !m.done) && s.missionsSeen != c.missions.date,
                    () {
                  c.audio.click();
                  showMissions(context, c);
                }),
                _MenuButton(Icons.card_giftcard_rounded, tr('daily'), c.dailyPending, () {
                  c.audio.click();
                  showDaily(context, c);
                }),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _MissionBar extends StatelessWidget {
  const _MissionBar(this.c);
  final GameController c;
  @override
  Widget build(BuildContext context) {
    final m = c.missions;
    return SizedBox(
      width: 260 * MediaQuery.textScalerOf(context).scale(1),
      child: Column(children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(tr('missions_progress', {'n': m.doneCount}),
              style: rubik(13, weight: 800, color: Palette.text.withValues(alpha: 0.7), letterSpacing: 1)),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: m.overall,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation(Palette.cyan),
          ),
        ),
      ]),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton(this.icon, this.label, this.badge, this.onTap);
  final IconData icon;
  final String label;
  final bool badge;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.07),
                  border: Border.all(color: Palette.cyan.withValues(alpha: 0.5), width: 1.5),
                ),
                child: Icon(icon, color: Palette.text, size: 28),
              ),
              if (badge)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFFF2B4A),
                      border: Border.all(color: Palette.bg, width: 2),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 4),
            Text(label, style: rubik(12, weight: 500, color: Palette.text.withValues(alpha: 0.8))),
          ]),
        ),
      );
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.icon, this.on, this.onTap, this.tooltip);
  final IconData icon;
  final bool on;
  final VoidCallback onTap;
  final String tooltip;
  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
        padding: const EdgeInsets.all(6),
        onPressed: onTap,
        icon: Icon(icon, color: on ? Palette.text : Palette.text.withValues(alpha: 0.3), size: 22),
      );
}

/// Título que late como un corazón (doble golpe) y cambia de brillo.
class _PulseTitle extends StatefulWidget {
  const _PulseTitle();
  @override
  State<_PulseTitle> createState() => _PulseTitleState();
}

class _PulseTitleState extends State<_PulseTitle> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat();
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  double _beat(double t) {
    // dos golpes rápidos: "pum-pum ... pum-pum"
    double hit(double at) => math.exp(-math.pow((t - at) * 14, 2).toDouble());
    return hit(0.08) + 0.6 * hit(0.26);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _a,
        builder: (_, _) {
          final b = MediaQuery.disableAnimationsOf(context) ? 0.0 : _beat(_a.value);
          final color = Color.lerp(Palette.pink, Palette.cyan, (math.sin(_a.value * math.pi * 2) + 1) / 4)!;
          return Transform.scale(
            scale: 1 + 0.08 * b,
            child: Text('PULSO',
                style: rubik(52, weight: 800, letterSpacing: 6, shadows: glow(color, 24 + 20 * b))),
          );
        },
      );
}

/// Texto parpadeante.
class Blink extends StatefulWidget {
  const Blink({super.key, required this.text, this.size = 18});
  final String text;
  final double size;
  @override
  State<Blink> createState() => _BlinkState();
}

class _BlinkState extends State<Blink> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: Tween(begin: 0.25, end: 1.0).animate(_a),
        child: Text(widget.text, style: rubik(widget.size, weight: 800, letterSpacing: 1.5, shadows: glow(Palette.cyan, 12))),
      );
}
