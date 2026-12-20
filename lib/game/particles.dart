import 'dart:math';
import 'dart:ui';

final _rng = Random();

double rnd(double a, double b) => a + _rng.nextDouble() * (b - a);

/// Partícula: velocidad 2–6 px/frame, fricción 0.95, vida 1→0 (-0.022/frame), radio 2–5.
class Particle {
  double x, y, vx, vy, r, life = 1;
  final Color color;
  final double gravity;
  final double decay;
  double rot = 0, vrot = 0;
  final bool confetti;

  Particle(this.x, this.y, this.vx, this.vy, this.r, this.color,
      {this.gravity = 0, this.decay = 0.022, this.confetti = false}) {
    if (confetti) vrot = rnd(-0.3, 0.3);
  }

  /// `f` = frames transcurridos (dt * 60), para ser independiente de los fps.
  bool update(double f) {
    x += vx * f;
    y += vy * f;
    final fr = pow(confetti ? 0.985 : 0.95, f).toDouble();
    vx *= fr;
    vy = vy * fr + gravity * f;
    rot += vrot * f;
    life -= decay * f;
    return life > 0;
  }
}

/// Onda expansiva: crece 4 px/frame desde R, opacidad 1→0 (-0.03/frame).
class Shockwave {
  double r, alpha = 1;
  final Color color;
  Shockwave(this.r, this.color);
  bool update(double f) {
    r += 4 * f;
    alpha -= 0.03 * f;
    return alpha > 0;
  }
}

/// Texto emergente: sube 30 px y se desvanece en ~50 frames.
class FloatText {
  final String text;
  final Color color;
  final double size;
  double age = 0;
  FloatText(this.text, this.color, {this.size = 30});
  double get t => (age / 50).clamp(0, 1);
  bool update(double f) {
    age += f;
    return age < 50;
  }
}

/// Moneda que vuela desde el anillo hasta el contador de monedas.
class FlyingCoin {
  final Offset from;
  double t = 0;
  final double delay;
  FlyingCoin(this.from, this.delay);
  bool update(double f) {
    t += f / 40;
    return t < 1 + delay;
  }

  double get p => ((t - delay).clamp(0, 1)).toDouble();
}

class ParticleSystem {
  final particles = <Particle>[];
  final waves = <Shockwave>[];
  final texts = <FloatText>[];
  final coins = <FlyingCoin>[];

  /// Monedas que llegaron al contador en este frame (para animarlo).
  int arrived = 0;

  void burst(Offset c, int n, Color color, {double minR = 2, double maxR = 5}) {
    for (var i = 0; i < n; i++) {
      final a = rnd(0, 2 * pi), s = rnd(2, 6);
      particles.add(Particle(c.dx, c.dy, cos(a) * s, sin(a) * s, rnd(minR, maxR), color));
    }
  }

  void spark(Offset c, Color color) {
    final a = rnd(0, 2 * pi), s = rnd(0.3, 1.2);
    particles.add(Particle(c.dx, c.dy, cos(a) * s, sin(a) * s, rnd(1, 2.4), color, decay: 0.05));
  }

  void confetti(Size size, int n, List<Color> colors) {
    for (var i = 0; i < n; i++) {
      particles.add(Particle(rnd(0, size.width), rnd(-size.height * 0.3, -10), rnd(-1.5, 1.5), rnd(1, 4),
          rnd(3, 6), colors[i % colors.length],
          gravity: 0.08, decay: 0.006, confetti: true));
    }
  }

  void wave(double r, Color c) => waves.add(Shockwave(r, c));

  void text(String s, Color c, {double size = 30}) {
    texts.add(FloatText(s, c, size: size));
    if (texts.length > 3) texts.removeAt(0);
  }

  void flyCoins(Offset from, int n) {
    for (var i = 0; i < n; i++) {
      coins.add(FlyingCoin(from + Offset(rnd(-14, 14), rnd(-14, 14)), i * 0.15));
    }
  }

  void update(double f) {
    particles.removeWhere((p) => !p.update(f));
    if (particles.length > 600) particles.removeRange(0, particles.length - 600);
    waves.removeWhere((w) => !w.update(f));
    texts.removeWhere((t) => !t.update(f));
    final before = coins.length;
    coins.removeWhere((c) => !c.update(f));
    arrived += before - coins.length;
  }

  void clear() {
    particles.clear();
    waves.clear();
    texts.clear();
    coins.clear();
  }
}
