import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../game/game_controller.dart';
import '../meta/storage.dart';
import '../meta/worlds.dart';
import '../theme/palette.dart';
import 'hud.dart';
import 'lives_ui.dart';
import 'menu_overlay.dart';
import '../l10n/strings.dart';

/// Overlay de fin de partida (no es pantalla nueva). Un toque reintenta.
class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay(this.c, {super.key});
  final GameController c;

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final earned = c.runCoins + c.bonusCoins;

    final String title;
    final Color color;
    final String sub;
    if (c.newRecord && c.score > 0) {
      title = tr('new_record');
      color = Palette.gold;
      sub = tr('points', {'n': c.score});
    } else if (c.nearMiss) {
      title = tr('almost');
      color = Palette.pink;
      sub = tr('almost_sub', {'n': c.score});
    } else {
      title = tr('game_over');
      color = Palette.pink;
      final faltan = c.store.best - c.score + 1;
      sub = tr('over_sub', {'b': c.store.best, 'n': faltan});
    }

    return SafeArea(
      child: Stack(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 18, 0),
          child: Row(children: [
            IconButton(
              tooltip: tr('menu'),
              onPressed: c.toMenu,
              icon: Icon(Icons.home_rounded, color: Palette.text.withValues(alpha: 0.75), size: 28),
            ),
            IgnorePointer(child: LivesCounter(c, compact: true)),
            const Spacer(),
            IgnorePointer(child: CoinCounter(c)),
          ]),
        ),
        IgnorePointer(
          child: Stack(children: [
            Positioned(
              left: 16,
              right: 16,
              top: h * 0.08,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Column(children: [
                  FittedBox(
                    child: Text(title, style: rubik(44, weight: 800, color: color, shadows: glow(color, 24))),
                  ),
                  const SizedBox(height: 6),
                  Text(sub, textAlign: TextAlign.center, style: rubik(16, color: Palette.text.withValues(alpha: 0.85))),
                ]),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  if (earned > 0) _Reveal(delay: 150, child: _CoinCount(c, earned)),
                  for (final m in c.completedMissions)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(tr('mission_done', {'m': m.text, 'n': m.reward}),
                          textAlign: TextAlign.center, style: rubik(14, weight: 800, color: Palette.cyan, shadows: glow(Palette.cyan, 8))),
                    ),
                  for (final b in c.runBadges)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(tr('badge', {'n': b}), style: rubik(14, weight: 800, color: Palette.gold)),
                    ),
                  if (c.levelUps.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(tr('level_up', {'n': c.levelUps.last}),
                          style: rubik(20, weight: 800, color: Palette.pink, shadows: glow(Palette.pink, 14))),
                    ),
                  const SizedBox(height: 12),
                  _Reveal(delay: 450, child: LevelBar(c, gained: c.runXp)),
                  const SizedBox(height: 90), // espacio para el botón Compartir
                  const _DelayedBlink(),
                ]),
              ),
            ),
          ]),
        ),
        // Botón Compartir (fuera del IgnorePointer para que reciba el toque)
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 84),
            child: _Reveal(delay: 800, child: _Pulse(child: _ShareButton(c))),
          ),
        ),
      ]),
    );
  }
}

class _ShareButton extends StatefulWidget {
  const _ShareButton(this.c);
  final GameController c;
  @override
  State<_ShareButton> createState() => _ShareButtonState();
}

class _ShareButtonState extends State<_ShareButton> {
  bool _copied = false;

  Future<void> _share() async {
    final text = widget.c.shareText;
    widget.c.audio.click();
    try {
      final r = await SharePlus.instance.share(ShareParams(text: text, title: 'PULSO'));
      if (r.status != ShareResultStatus.unavailable) return;
    } catch (_) {}
    // Sin menú de compartir (p. ej. Chrome de escritorio): copiar al portapapeles.
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Palette.pink,
          foregroundColor: Palette.white,
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          shape: const StadiumBorder(),
          elevation: 8,
          shadowColor: Palette.pink,
        ),
        onPressed: _share,
        icon: Icon(_copied ? Icons.check_rounded : Icons.share_rounded),
        label: Text(_copied ? tr('copied') : tr('challenge'),
            style: rubik(16, weight: 800, color: Palette.white, letterSpacing: 1)),
      );
}

/// Barra de nivel: siempre "casi llena" para invitar a otra partida.
class LevelBar extends StatelessWidget {
  const LevelBar(this.c, {super.key, this.gained = 0});
  final GameController c;
  final int gained;
  @override
  Widget build(BuildContext context) {
    final s = c.store;
    final need = xpForLevel(s.level);
    final ratio = s.level >= Worlds.maxLevel ? 1.0 : (s.xp / need).clamp(0.0, 1.0);
    return SizedBox(
      width: 260 * MediaQuery.textScalerOf(context).scale(1),
      child: Column(children: [
        // FittedBox: si el texto no cabe (letra grande, celular angosto) se achica.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(s.level >= Worlds.maxLevel ? tr('max_level') : tr('level_world', {'n': s.level, 'w': Worlds.of(s.level).name}),
                style: rubik(13, weight: 800, color: Palette.cyan, letterSpacing: 1)),
            const SizedBox(width: 16),
            Text(gained > 0 ? '+$gained XP  ·  ${s.xp}/$need' : '${s.xp}/$need XP',
                style: rubik(12, weight: 500, color: Palette.text.withValues(alpha: 0.7))),
          ]),
        ),
        const SizedBox(height: 5),
        // Se llena desde donde estabas antes de la partida (si no subiste de nivel).
        _XpBar(
          from: gained > 0 && c.levelUps.isEmpty ? ((s.xp - gained) / need).clamp(0.0, 1.0) : 0,
          to: ratio,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(s.level >= Worlds.maxLevel ? '★ ★ ★' : tr('xp_left', {'n': need - s.xp, 'l': s.level + 1}),
              style: rubik(11, color: Palette.text.withValues(alpha: 0.55))),
        ),
      ]),
    );
  }
}

/// "Toca para reintentar" aparece tras el bloqueo de 450 ms.
class _DelayedBlink extends StatelessWidget {
  const _DelayedBlink();
  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: Future.delayed(const Duration(milliseconds: 450)),
        builder: (_, snap) => snap.connectionState == ConnectionState.done
            ? Blink(text: tr('tap_retry'), size: 20)
            : const SizedBox(height: 26),
      );
}


// =====================================================================
//  Efectos de recompensa
// =====================================================================

/// Aparece con un pequeño salto, después de [delay] ms (efecto cascada).
class _Reveal extends StatelessWidget {
  const _Reveal({required this.delay, required this.child});
  final int delay;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 450 + delay),
        curve: Interval(delay / (450 + delay), 1, curve: Curves.easeOutBack),
        builder: (_, v, child) => Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: child),
        ),
        child: child,
      );
}

/// Monedas que cuentan hacia arriba con un "tic" que sube de tono y un salto final.
class _CoinCount extends StatefulWidget {
  const _CoinCount(this.c, this.earned);
  final GameController c;
  final int earned;
  @override
  State<_CoinCount> createState() => _CoinCountState();
}

class _CoinCountState extends State<_CoinCount> with SingleTickerProviderStateMixin {
  late final AnimationController _a;
  int _shown = 0, _ticks = 0;

  @override
  void initState() {
    super.initState();
    _a = AnimationController(vsync: this, duration: Duration(milliseconds: 600 + widget.earned.clamp(0, 40) * 25))
      ..addListener(_tick);
    // Empieza cuando ya apareció (efecto cascada).
    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) _a.forward();
    });
  }

  void _tick() {
    final v = (Curves.easeOut.transform(_a.value) * widget.earned).round();
    if (v != _shown) {
      _shown = v;
      // Máximo ~14 tics para que no sature; el tono sube con cada uno.
      if (_ticks < 14 && (v == widget.earned || v % (widget.earned ~/ 14 + 1) == 0)) {
        widget.c.audio.tick(_ticks++);
      }
      if (v == widget.earned) widget.c.haptics.light();
    }
    setState(() {});
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _a.isCompleted;
    return TweenAnimationBuilder<double>(
      key: ValueKey(done),
      tween: Tween(begin: done ? 1.35 : 1, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.elasticOut,
      builder: (_, sc, child) => Transform.scale(scale: sc, child: child),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('+$_shown', style: rubik(30, weight: 800, color: Palette.gold, shadows: glow(Palette.gold, done ? 22 : 12))),
        const SizedBox(width: 8),
        const CoinIcon(size: 24),
      ]),
    );
  }
}

/// Barra de XP con degradado, brillo que la recorre y llenado animado.
class _XpBar extends StatefulWidget {
  const _XpBar({required this.from, required this.to});
  final double from, to;
  @override
  State<_XpBar> createState() => _XpBarState();
}

class _XpBarState extends State<_XpBar> with TickerProviderStateMixin {
  late final _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward();
  late final _shine = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _fill.dispose();
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([_fill, _shine]),
        builder: (_, _) {
          final t = Curves.easeOutCubic.transform(_fill.value);
          final v = widget.from + (widget.to - widget.from) * t;
          return SizedBox(
            height: 11,
            child: LayoutBuilder(builder: (_, box) {
              final w = box.maxWidth * v;
              return Stack(children: [
                Container(
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                ),
                Container(
                  width: w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(colors: [Palette.cyan, Color(0xFF7C8CFF), Palette.pink]),
                    boxShadow: [BoxShadow(color: Palette.cyan.withValues(alpha: 0.6), blurRadius: 10)],
                  ),
                ),
                // Brillo que recorre la parte llena.
                if (w > 24)
                  Positioned(
                    left: (w - 24) * _shine.value,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: LinearGradient(colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                  ),
              ]);
            }),
          );
        },
      );
}

/// Latido suave con resplandor (invita a tocar).
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return AnimatedBuilder(
      animation: _a,
      builder: (_, child) {
        final t = _a.value;
        final b = math.exp(-math.pow((t - 0.1) * 10, 2).toDouble()) + 0.5 * math.exp(-math.pow((t - 0.28) * 10, 2).toDouble());
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            boxShadow: [BoxShadow(color: Palette.pink.withValues(alpha: 0.35 + 0.35 * b), blurRadius: 14 + 18 * b)],
          ),
          child: Transform.scale(scale: 1 + 0.05 * b, child: child),
        );
      },
      child: widget.child,
    );
  }
}
