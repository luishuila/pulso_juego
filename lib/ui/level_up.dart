import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../game/game_painter.dart';
import '../l10n/strings.dart';
import '../meta/worlds.dart';
import '../theme/palette.dart';
import 'hud.dart';

/// Pantalla grande de "¡SUBISTE DE NIVEL!": muestra el aro nuevo, el mundo
/// (si cambió) y las monedas ganadas. Así cada nivel se siente como un logro.
class LevelUpOverlay extends StatefulWidget {
  const LevelUpOverlay(this.c, {super.key});
  final GameController c;
  @override
  State<LevelUpOverlay> createState() => _LevelUpOverlayState();
}

class _LevelUpOverlayState extends State<LevelUpOverlay> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final level = c.store.level;
    final world = Worlds.of(level);
    final newWorld = c.levelUps.any(Worlds.isNewWorld);
    final max = level >= Worlds.maxLevel;
    final color = world.ring == const Color(0xFFFFFFFF) || world.ring == const Color(0xFFF4F1FF) ? Palette.cyan : world.ring;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        color: Colors.black.withValues(alpha: 0.72),
        alignment: Alignment.center,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.5, end: 1),
          duration: const Duration(milliseconds: 650),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (newWorld) ...[
                Text(tr('new_world'), style: rubik(18, weight: 800, color: Palette.gold, letterSpacing: 3, shadows: glow(Palette.gold, 12))),
                FittedBox(
                  child: Text(world.name.toUpperCase(),
                      style: rubik(40, weight: 800, color: color, letterSpacing: 2, shadows: glow(color, 24))),
                ),
                const SizedBox(height: 6),
              ] else
                Text(tr('level_up_title'),
                    style: rubik(18, weight: 800, color: Palette.gold, letterSpacing: 3, shadows: glow(Palette.gold, 12))),

              // El aro nuevo, girando, con el número de nivel dentro.
              SizedBox(
                width: 220,
                height: 220,
                child: AnimatedBuilder(
                  animation: _a,
                  builder: (_, _) => CustomPaint(
                    painter: _RingPreview(level, _a.value * 6),
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(max ? tr('max_level') : tr('level', {'n': ''}).trim(),
                            style: rubik(14, weight: 800, color: Palette.text.withValues(alpha: 0.7), letterSpacing: 2)),
                        Text('$level', style: rubik(64, weight: 800, shadows: glow(color, 24))),
                      ]),
                    ),
                  ),
                ),
              ),

              Text(world.name,
                  textAlign: TextAlign.center, style: rubik(15, weight: 500, color: Palette.text.withValues(alpha: 0.8))),
              const SizedBox(height: 4),
              Text(tr('new_ring'), style: rubik(13, color: Palette.text.withValues(alpha: 0.6))),
              const SizedBox(height: 14),
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('+${c.levelUpCoins}', style: rubik(30, weight: 800, color: Palette.gold, shadows: glow(Palette.gold, 12))),
                const SizedBox(width: 8),
                const CoinIcon(size: 24),
              ]),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Palette.bg,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: const StadiumBorder(),
                ),
                onPressed: c.dismissLevelUp,
                child: Text(tr('awesome'), style: rubik(18, weight: 800, color: Palette.bg)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _RingPreview extends CustomPainter {
  _RingPreview(this.level, this.time);
  final int level;
  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    final ctr = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 24;
    drawLevelRing(canvas, ctr, r, 1, level, time);
  }

  @override
  bool shouldRepaint(covariant _RingPreview old) => old.time != time || old.level != level;
}
