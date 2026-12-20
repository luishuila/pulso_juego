import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/palette.dart';
import '../meta/worlds.dart';
import 'game_controller.dart';
import '../l10n/strings.dart';

/// Dibuja fondo, anillo, zona, punto, estela, puntaje y efectos.
class GamePainter extends CustomPainter {
  GamePainter(this.c) : super(repaint: c.frame);

  final GameController c;

  static final _stars = List.generate(70, (i) {
    final r = Random(i * 7919);
    return (r.nextDouble(), r.nextDouble(), r.nextDouble() * 1.6 + 0.4, r.nextDouble() * 6);
  });

  final Map<String, TextPainter> _textCache = {};

  @override
  void paint(Canvas canvas, Size size) {
    c.size = size;
    final ctr = c.center;
    final R = c.R;

    _background(canvas, size, ctr);

    canvas.save();
    if (c.shake > 0.2 && !c.reduceMotion) {
      final r = Random();
      canvas.translate((r.nextDouble() - 0.5) * c.shake, (r.nextDouble() - 0.5) * c.shake);
    }

    // Anillo base: color del mundo + marcas que aumentan con cada nivel.
    drawLevelRing(canvas, ctr, R, c.k, c.store.level, c.time);

    // FIEBRE: anillo arcoíris girando
    if (c.fever) {
      final rect = Rect.fromCircle(center: ctr, radius: R);
      final shader = SweepGradient(
        colors: const [Palette.pink, Palette.gold, Palette.cyan, Color(0xFF9D5CFF), Palette.pink],
        transform: GradientRotation(c.time * 3),
      ).createShader(rect);
      canvas.drawCircle(
          ctr,
          R,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 26
            ..shader = shader
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
      canvas.drawCircle(
          ctr,
          R,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..shader = shader);
    }

    // Ondas
    for (final w in c.fx.waves) {
      canvas.drawCircle(
          ctr,
          w.r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = w.color.withValues(alpha: w.alpha.clamp(0, 1) * 0.7));
    }

    _zone(canvas, ctr, R);
    _trail(canvas);
    _dot(canvas);

    if (c.gameplayVisible) _score(canvas, ctr, R);

    _particles(canvas);
    _floatTexts(canvas, ctr, R, size);
    canvas.restore();

    _coins(canvas);

    if (c.flash > 0.01 && !c.reduceMotion) {
      canvas.drawRect(Offset.zero & size, Paint()..color = c.flashColor.withValues(alpha: c.flash.clamp(0, 1)));
    }
  }

  // ---------------------------------------------------------------------

  /// Gradiente radial cuyo tono evoluciona con el puntaje y "late" en cada acierto.
  void _background(Canvas canvas, Size size, Offset ctr) {
    final s = c.score;
    double hue, sat = 0.8, light = 0.35;
    switch (c.themeSkin) {
      case 'theme_ocean':
        hue = 175 + (s * 4) % 70;
      case 'theme_sunset':
        hue = (330 + s * 4) % 360;
        light = 0.38;
      case 'theme_galaxy':
        hue = (255 + s * 6) % 360;
        light = 0.26;
      default:
        // Fondo del MUNDO actual (cambia cada 10 niveles) + un toque por nivel.
        final w = Worlds.of(c.store.level);
        hue = (w.hue + (Worlds.step(c.store.level) - 1) * 4 + s * 3) % 360;
        sat = w.sat;
        light = w.light;
        if (w.rainbow) hue = (hue + c.time * 30) % 360;
    }
    if (c.fever) {
      // FIEBRE: el fondo recorre el arcoíris y late con el ritmo.
      hue = (hue + c.time * 90) % 360;
      light = 0.36 + 0.06 * sin(c.time * 9);
    }
    final inner = HSLColor.fromAHSL(1, hue.toDouble(), sat, (light * (1 + c.bgPulse * 0.35)).clamp(0, 0.7)).toColor();
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(0, (ctr.dy / size.height) * 2 - 1),
          radius: 1.1,
          colors: [inner, Color.lerp(inner, Palette.bg, 0.65)!, Palette.bg],
          stops: const [0, 0.45, 1],
        ).createShader(rect),
    );

    if (c.themeSkin == 'theme_galaxy' || (c.themeSkin == 'theme_neon' && Worlds.of(c.store.level).stars)) {
      final p = Paint();
      for (final (x, y, r, ph) in _stars) {
        p.color = Colors.white.withValues(alpha: 0.35 + 0.35 * sin(c.time * 1.5 + ph));
        canvas.drawCircle(Offset(x * size.width, y * size.height), r, p);
      }
    }
  }

  void _zone(Canvas canvas, Offset ctr, double R) {
    final color = c.gold ? Palette.gold : Palette.cyan;
    final breath = 1 + sin(c.time * 1000 / 180) * 0.04;
    final rect = Rect.fromCircle(center: ctr, radius: R);
    final start = c.tgt - c.wid / 2;

    canvas.drawArc(
        rect,
        start,
        c.wid,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (18 * breath + 8) * c.k
          ..color = color.withValues(alpha: 0.75)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28));
    canvas.drawArc(
        rect,
        start,
        c.wid,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18 * breath * c.k
          ..color = color);

    // Centro perfecto
    final pw = c.wid * 0.14;
    canvas.drawArc(
        rect,
        c.tgt - pw / 2,
        pw,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8 * c.k
          ..color = Palette.white);
  }

  Color _dotColor([double offset = 0]) {
    switch (c.dotSkin) {
      case 'dot_lime':
        return const Color(0xFFA6FF3D);
      case 'dot_violet':
        return const Color(0xFF9D5CFF);
      case 'dot_gold':
        return Palette.gold;
      case 'dot_rainbow':
        return HSVColor.fromAHSV(1, (c.time * 120 + offset * 40) % 360, 0.85, 1).toColor();
      case 'dot_aurora':
        final t = (sin(c.time * 2 + offset * 0.5) + 1) / 2;
        return Color.lerp(const Color(0xFF29FFC6), const Color(0xFFB45CFF), t)!;
      default:
        return Palette.pink;
    }
  }

  void _trail(Canvas canvas) {
    final a = c.displayAng;
    final step = 0.05 * min(2.0, max(0.6, c.spd / 2.1));
    final p = Paint();
    switch (c.trailSkin) {
      case 'trail_fire':
        p.blendMode = BlendMode.plus;
        for (var k = 10; k >= 1; k--) {
          final t = k / 10;
          final pos = c.pointAt(a - c.dir * k * step * 0.8) + Offset(sin(c.time * 30 + k) * 2, cos(c.time * 25 + k) * 2);
          p.color = Color.lerp(const Color(0xFFFFE066), const Color(0xFFFF2B2B), t)!.withValues(alpha: (1 - t) * 0.8);
          canvas.drawCircle(pos, 13 * c.k * (1 - t * 0.6), p);
        }
      case 'trail_comet':
        for (var k = 16; k >= 1; k--) {
          final t = k / 16;
          p.color = const Color(0xFF9FE8FF).withValues(alpha: (1 - t) * 0.7);
          canvas.drawCircle(c.pointAt(a - c.dir * k * step * 0.7), 11 * c.k * (1 - t * 0.85), p);
        }
      default: // clásica (y chispas, que añade partículas)
        for (var k = 6; k >= 1; k--) {
          p.color = _dotColor(k.toDouble()).withValues(alpha: (1 - k / 7) * 0.55);
          canvas.drawCircle(c.pointAt(a - c.dir * k * step), 12 * c.k * (1 - k / 9), p);
        }
    }
  }

  void _dot(Canvas canvas) {
    final pos = c.pointAt(c.displayAng);
    canvas.drawCircle(
        pos,
        16 * c.k,
        Paint()
          ..color = _dotColor()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30));
    canvas.drawCircle(pos, 15 * c.k, Paint()..color = _dotColor().withValues(alpha: 0.6));
    canvas.drawCircle(pos, 12 * c.k, Paint()..color = Colors.white);
  }

  void _score(Canvas canvas, Offset ctr, double R) {
    final size = R * 0.55 * (1 + 0.18 * c.scorePulse);
    final tp = _text('${c.score}', rubik(size, weight: 800, shadows: glow(Palette.text, 20)), '${c.score}@${size.toStringAsFixed(1)}');
    tp.paint(canvas, ctr - Offset(tp.width / 2, tp.height / 2));

    if (c.combo >= 3 && c.phase == GamePhase.playing) {
      final rp = _text(tr('streak_hud', {'n': c.combo}), rubik(18, weight: 800, color: Palette.gold, shadows: glow(Palette.gold, 10)),
          'racha${c.combo}${L.code}');
      rp.paint(canvas, ctr + Offset(-rp.width / 2, R * 0.42));
    }
    if (_textCache.length > 120) _textCache.clear();
  }

  TextPainter _text(String s, TextStyle st, String key) {
    return _textCache.putIfAbsent(key, () => TextPainter(text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr)..layout());
  }

  void _particles(Canvas canvas) {
    final p = Paint();
    for (final q in c.fx.particles) {
      p.color = q.color.withValues(alpha: q.life.clamp(0, 1));
      if (q.confetti) {
        canvas.save();
        canvas.translate(q.x, q.y);
        canvas.rotate(q.rot);
        canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: q.r * 1.6, height: q.r), p);
        canvas.restore();
      } else {
        canvas.drawCircle(Offset(q.x, q.y), q.r, p);
      }
    }
  }

  void _floatTexts(Canvas canvas, Offset ctr, double R, Size size) {
    for (var i = 0; i < c.fx.texts.length; i++) {
      final t = c.fx.texts[i];
      final e = Curves.easeOut.transform(t.t);
      final alpha = t.t < 0.6 ? 1.0 : 1 - (t.t - 0.6) / 0.4;
      final tp = TextPainter(
        text: TextSpan(
            text: t.text,
            style: rubik(t.size, weight: 800, color: t.color.withValues(alpha: alpha), shadows: glow(t.color.withValues(alpha: alpha), 14))),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: size.width);
      final y = ctr.dy - R - 70 - 30 * e - (c.fx.texts.length - 1 - i) * 34;
      tp.paint(canvas, Offset(ctr.dx - tp.width / 2, y));
    }
  }

  void _coins(Canvas canvas) {
    final target = c.coinTarget;
    for (final k in c.fx.coins) {
      if (k.t < k.delay) continue;
      final p = Curves.easeInCubic.transform(k.p);
      final mid = Offset((k.from.dx + target.dx) / 2 + 60, min(k.from.dy, target.dy) - 40);
      final pos = Offset(
        (1 - p) * (1 - p) * k.from.dx + 2 * (1 - p) * p * mid.dx + p * p * target.dx,
        (1 - p) * (1 - p) * k.from.dy + 2 * (1 - p) * p * mid.dy + p * p * target.dy,
      );
      canvas.drawCircle(pos, 9, Paint()
        ..color = Palette.gold
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
      canvas.drawCircle(pos, 7, Paint()..color = Palette.gold);
      canvas.drawCircle(pos, 4, Paint()..color = const Color(0xFFFFF0A8));
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter old) => old.c != c;
}

/// Aro del nivel [level]: color del mundo y marcas brillantes que aumentan con
/// cada nivel. Se usa en el juego y en la pantalla de "¡Subiste de nivel!".
void drawLevelRing(Canvas canvas, Offset ctr, double R, double k, int level, double time) {
  final w = Worlds.of(level);
  final rect = Rect.fromCircle(center: ctr, radius: R);
  final base = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 18 * k;
  if (w.rainbow) {
    base.shader = SweepGradient(
      colors: [for (var h = 0; h <= 360; h += 60) HSVColor.fromAHSV(0.22, h % 360.0, 0.8, 1).toColor()],
      transform: GradientRotation(time * 0.6),
    ).createShader(rect);
  } else {
    base.color = w.ring.withValues(alpha: 0.12);
  }
  canvas.drawCircle(ctr, R, base);

  // Marcas: 4, 6, 8 … 22 según el nivel dentro del mundo. Giran despacio.
  final n = Worlds.ticks(level);
  final glowP = Paint()
    ..color = w.ring.withValues(alpha: 0.35)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
  final dotP = Paint()..color = w.ring.withValues(alpha: 0.75);
  for (var i = 0; i < n; i++) {
    final a = i * 2 * pi / n + time * 0.15;
    final p = ctr + Offset(cos(a), sin(a)) * (R + 17 * k);
    canvas.drawCircle(p, 3.2 * k, glowP);
    canvas.drawCircle(p, 1.8 * k, dotP);
  }
}
