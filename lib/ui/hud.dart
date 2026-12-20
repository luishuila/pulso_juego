import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../theme/palette.dart';
import '../l10n/strings.dart';

/// Moneda dibujada (no depende de emojis ni fuentes externas).
class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 18});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.gold,
          border: Border.all(color: const Color(0xFFFFF0A8), width: size * 0.12),
          boxShadow: [BoxShadow(color: Palette.gold.withValues(alpha: 0.6), blurRadius: size * 0.6)],
        ),
      );
}

class CoinCounter extends StatelessWidget {
  const CoinCounter(this.c, {super.key});
  final GameController c;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: c.frame,
        builder: (_, _, _) => Row(mainAxisSize: MainAxisSize.min, children: [
          Text('${c.displayCoins.round()}', style: rubik(20, weight: 800, color: Palette.gold, shadows: glow(Palette.gold, 10))),
          const SizedBox(width: 6),
          const CoinIcon(),
        ]),
      );
}

/// HUD mínimo durante la partida: récord (izq.) y monedas (der.).
class Hud extends StatelessWidget {
  const Hud(this.c, {super.key});
  final GameController c;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(children: [
              Text(tr('record_n', {'n': c.store.best}), style: rubik(14, weight: 800, color: Palette.text.withValues(alpha: 0.6), letterSpacing: 1.5)),
              const Spacer(),
              CoinCounter(c),
            ]),
          ),
        ),
      );
}
