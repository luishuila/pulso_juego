import 'dart:async';

import 'package:flutter/material.dart';

import '../game/game_controller.dart';
import '../meta/lives.dart';
import '../theme/palette.dart';
import '../l10n/strings.dart';

/// Corazones + "+1 en 4:32". Se actualiza cada fotograma.
class LivesCounter extends StatelessWidget {
  const LivesCounter(this.c, {super.key, this.compact = false});
  final GameController c;
  final bool compact;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: c.frame,
        builder: (_, _, _) {
          final lives = c.store.lives;
          final next = c.timeToNextLife;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < Lives.max; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(
                    i < lives ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: compact ? 16 : 20,
                    color: i < lives ? Palette.pink : Palette.text.withValues(alpha: 0.3),
                    shadows: i < lives ? glow(Palette.pink, 8) : null,
                  ),
                ),
            ]),
            if (next != null)
              Text(tr('next_life_in', {'t': Lives.format(next)}),
                  style: rubik(compact ? 11 : 12, weight: 800, color: Palette.text.withValues(alpha: 0.65))),
          ]);
        },
      );
}

/// Aviso "¡Sin vidas!": cuenta regresiva y anuncio para recuperar una vida.
class NoLivesOverlay extends StatelessWidget {
  const NoLivesOverlay(this.c, {super.key});
  final GameController c;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {},
        child: Container(
          color: Colors.black.withValues(alpha: 0.7),
          alignment: Alignment.center,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.7, end: 1),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              margin: const EdgeInsets.all(28),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: const Color(0xFF17123A),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: Palette.pink.withValues(alpha: 0.5)),
                boxShadow: [BoxShadow(color: Palette.pink.withValues(alpha: 0.25), blurRadius: 30)],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.heart_broken_rounded, color: Palette.pink, size: 56),
                const SizedBox(height: 8),
                Text(tr('no_lives'), style: rubik(28, weight: 800, color: Palette.pink, shadows: glow(Palette.pink, 16))),
                const SizedBox(height: 10),
                Text(tr('next_life'), style: rubik(14, color: Palette.text.withValues(alpha: 0.7))),
                ValueListenableBuilder<int>(
                  valueListenable: c.frame,
                  builder: (_, _, _) {
                    final next = c.timeToNextLife;
                    return Text(next == null ? tr('ready') : Lives.format(next),
                        style: rubik(44, weight: 800, shadows: glow(Palette.cyan, 14)));
                  },
                ),
                Text(tr('regen_info', {'n': Lives.regen.inMinutes}),
                    style: rubik(12, color: Palette.text.withValues(alpha: 0.55))),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Palette.gold,
                    foregroundColor: Palette.bg,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: c.watchAd,
                  icon: const Icon(Icons.play_circle_fill_rounded),
                  label: Text(tr('watch_ad'), style: rubik(15, weight: 800, color: Palette.bg)),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: c.closeNoLives,
                  child: Text(tr('wait'), style: rubik(15, weight: 800, color: Palette.text.withValues(alpha: 0.7))),
                ),
              ]),
            ),
          ),
        ),
      );
}

/// Anuncio con recompensa.
///
/// SIMULADO: muestra una pantalla de 5 s. Para anuncios reales, reemplazar este
/// widget por AdMob (`google_mobile_ads`, RewardedAd) y llamar a
/// `c.adFinished(completed: true)` en `onUserEarnedReward`.
class AdOverlay extends StatefulWidget {
  const AdOverlay(this.c, {super.key});
  final GameController c;
  @override
  State<AdOverlay> createState() => _AdOverlayState();
}

class _AdOverlayState extends State<AdOverlay> {
  static const _duration = 5;
  int _left = _duration;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _left <= 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Container(
        color: Colors.black,
        child: SafeArea(
          child: Stack(children: [
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.campaign_rounded, size: 72, color: Palette.text.withValues(alpha: 0.5)),
                const SizedBox(height: 12),
                Text(tr('ad'), style: rubik(26, weight: 800, letterSpacing: 4)),
                const SizedBox(height: 6),
                Text(tr('ad_placeholder'),
                    style: rubik(13, color: Palette.text.withValues(alpha: 0.5))),
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  child: LinearProgressIndicator(
                    value: 1 - _left / _duration,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation(Palette.gold),
                  ),
                ),
              ]),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: done
                  ? FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: Palette.pink, shape: const StadiumBorder()),
                      onPressed: () => widget.c.adFinished(completed: true),
                      icon: const Icon(Icons.favorite_rounded, color: Colors.white),
                      label: Text(tr('plus_life'), style: rubik(15, weight: 800, color: Colors.white)),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(20)),
                      child: Text(tr('reward_in', {'n': _left}), style: rubik(14, weight: 800)),
                    ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: IconButton(
                tooltip: tr('close_no_reward'),
                onPressed: () => widget.c.adFinished(completed: false),
                icon: Icon(Icons.close_rounded, color: Palette.text.withValues(alpha: 0.5)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
