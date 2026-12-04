import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_typography.dart';
import '../../theme/opening_colors.dart';
import '../../widgets/seal_badge.dart';

/// The opening film, played by [SplashScreen] before the welcome pages:
/// "Tinagba", a paper-cut pop-up of Iriga's harvest morning (2026-12-04).
///
/// Tinagba is Iriga's first-harvest thanksgiving, held every 11 February,
/// when decorated carabao carts carry the harvest through the city. The film
/// is a pop-up book of that morning, every piece cut from flat paper with a
/// soft shadow under it, drawn for a 360 x 760 phone and scaled to cover any
/// screen:
///
/// * 0 - 0.8 s: a gold sun appears on the launch screen's navy and opens the
///   morning sky out from itself.
/// * 0.35 - 1.6 s: the page pops up, back to front: the far ridge, Mount
///   Iriga with its breached crater, the near hills, Lake Buhi, three rice
///   terraces from young green to ripe gold, the foreground rice.
/// * 1.2 - 3.3 s: sinarapan, Lake Buhi's tiny fish, leap from the water;
///   festival bunting drops in across the sky and swings.
/// * 1.45 - 3.0 s: a carabao pulls a Tinagba cart, piled with the harvest
///   under an arch of flags, across the terraces.
/// * 2.95 - 3.9 s: the morning softens behind a paper veil, a rosette spins
///   open, the seal flips onto it, and confetti bursts.
/// * 4.15 - 5.0 s: the name and the city's motto rise.
///
/// Everything is painted here except the seal, which is the welcome pages'
/// [SealBadge], so it can fly into their header when the film hands over.
class OpeningFilm extends StatelessWidget {
  const OpeningFilm({super.key, required this.time});

  /// Seconds into the film. Past [end] the bunting, clouds and sun keep
  /// moving gently.
  final double time;

  /// The film's length: the name and motto are fully in.
  static const end = 5.0;

  /// From here the light morning sky is behind the status bar.
  static const lightFrom = .6;

  /// The name, and the city's motto from its seal.
  static const title = 'LUNGSOD NG IRIGA';
  static const tagline = 'I-RAGA SA SUMAGANG';

  /// Nothing to load: every piece is drawn in code. Kept so the splash can
  /// ask, should the film ever take artwork again.
  static Future<void> preload() async {}

  @override
  Widget build(BuildContext context) {
    final t = time;
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final scale = math.max(size.width / _w, size.height / _h);
        final offset = Offset((size.width - _w * scale) / 2, (size.height - _h * scale) / 2);
        Widget design(Widget child) => Positioned(
          left: offset.dx,
          top: offset.dy,
          width: _w * scale,
          height: _h * scale,
          child: FittedBox(fit: BoxFit.fill, child: SizedBox(width: _w, height: _h, child: child)),
        );

        final flip = _oC(_seg(t, 3.25, 3.8));
        final float = math.sin((t - 3.8) * 2.2) * 2.5 * _seg(t, 3.8, 4.3);
        final tp = _oC(_seg(t, 4.15, 4.7));
        final gp = _oC(_seg(t, 4.3, 4.85));

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              design(CustomPaint(painter: _ScenePainter(t))),
              design(CustomPaint(painter: _RosettePainter(t))),
              design(
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: _sealC.dx - _sealR,
                      top: _sealC.dy - _sealR + float,
                      width: _sealR * 2,
                      height: _sealR * 2,
                      child: Opacity(
                        opacity: _seg(t, 3.25, 3.32),
                        alwaysIncludeSemantics: true,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, .0016)
                            ..rotateY((1 - flip) * math.pi / 2),
                          child: Hero(
                            tag: irigaSealHeroTag,
                            flightShuttleBuilder: sealFlightShuttle,
                            child: SealBadge(shadow: .6 * flip, semanticLabel: 'Official seal of the City of Iriga'),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              design(CustomPaint(painter: _ConfettiPainter(t))),
              design(
                Stack(
                  children: [
                    Positioned(
                      left: 15,
                      width: _w - 30,
                      top: 436 + 14 * (1 - tp),
                      child: Opacity(
                        opacity: tp,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            OpeningFilm.title,
                            textAlign: TextAlign.center,
                            style: AppTypography.openingTitle.copyWith(
                              color: OpeningColors.ink,
                              shadows: [Shadow(color: OpeningColors.paper.withValues(alpha: .9), blurRadius: 10)],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      width: _w,
                      top: 478 + 12 * (1 - gp),
                      child: Opacity(
                        opacity: gp,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Rule(grow: gp, from: Alignment.centerRight),
                            const SizedBox(width: 10),
                            // Shrinks rather than overflows at a large text size.
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  OpeningFilm.tagline,
                                  style: AppTypography.openingTagline.copyWith(
                                    color: OpeningColors.mottoInk,
                                    fontWeight: FontWeight.w700,
                                    shadows: [Shadow(color: OpeningColors.paper.withValues(alpha: .9), blurRadius: 8)],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            _Rule(grow: gp, from: Alignment.centerLeft),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// One of the rules either side of the motto, drawn out from the text.
class _Rule extends StatelessWidget {
  const _Rule({required this.grow, required this.from});

  final double grow;
  final Alignment from;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scaleX: grow,
    alignment: from,
    child: Container(width: 26, height: 1.5, color: OpeningColors.mottoInk),
  );
}

// ---------------------------------------------------------------------------
// The film's clock and stage.

const _w = 360.0, _h = 760.0;

/// Where the sun stands, and where the rosette and seal open.
const _sunC = Offset(256, 212);
const _sealC = Offset(180, 292);
const _sealR = 100.0;

/// The tops of the layers, back to front.
const _lakeTop = 480.0, _terrace1 = 528.0, _terrace2 = 574.0, _terrace3 = 630.0, _near = 702.0;

double _cl(double x) => x.clamp(0.0, 1.0);
double _seg(double t, double a, double b) => _cl((t - a) / (b - a));
double _lerp(double a, double b, double p) => a + (b - a) * p;
double _oC(double p) => 1 - math.pow(1 - p, 3).toDouble();
double _ioC(double p) => p < .5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3) / 2;

/// Out with a little overshoot: a pop-up piece springing upright.
double _oB(double p) {
  if (p <= 0) return 0;
  if (p >= 1) return 1;
  const c1 = 1.70158, c3 = c1 + 1;
  return 1 + c3 * math.pow(p - 1, 3) + c1 * math.pow(p - 1, 2);
}

/// How far a layer that starts popping at [start] has sprung up.
double _pop(double t, double start) => _oB(_seg(t, start, start + .55));

Color _a(Color c, double alpha) => c.withValues(alpha: _cl(alpha) * c.a);

/// Draws one piece of paper: a soft shadow under it, the paper, and a faint
/// light along its cut edge.
void _paper(Canvas canvas, Path path, Color color, {double lift = 1}) {
  canvas.drawPath(
    path.shift(Offset(0, 3 * lift)),
    Paint()
      ..color = OpeningColors.paperShadow.withValues(alpha: .2)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * lift),
  );
  canvas.drawPath(path, Paint()..color = color);
  canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = Colors.white.withValues(alpha: .22),
  );
}

/// A strip of paper whose top edge waves, running off both sides and down.
Path _strip(double top, double amp, double wave, double phase, {double bottom = _h + 60}) {
  final path = Path()
    ..moveTo(-40, bottom)
    ..lineTo(-40, top + amp * math.sin(-40 / wave + phase));
  for (var x = -40.0; x <= _w + 40; x += 6) {
    path.lineTo(x, top + amp * math.sin(x / wave + phase));
  }
  return path
    ..lineTo(_w + 40, bottom)
    ..close();
}

/// Seeded randomness, so the confetti falls the same way every time.
class _Rnd {
  int _seed = 11;
  double next() {
    _seed = _seed * 16807 % 2147483647;
    return _seed / 2147483647;
  }
}

const _flagColors = [
  OpeningColors.flagRed,
  OpeningColors.flagGold,
  OpeningColors.flagBlue,
  OpeningColors.flagGreen,
  OpeningColors.paper,
];

// ---------------------------------------------------------------------------
// The pop-up page.

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    _sky(canvas);
    _clouds(canvas);
    _layer(canvas, .35, _ridge);
    _layer(canvas, .45, _mountain);
    _layer(canvas, .6, (c) => _paper(c, _strip(458, 14, 46, 1.2), OpeningColors.hillNear));
    _layer(canvas, .72, _lake);
    _fish(canvas);
    _layer(canvas, .82, (c) => _terrace(c, _terrace1, OpeningColors.riceYoung, 0, false));
    _layer(canvas, .92, (c) => _terrace(c, _terrace2, OpeningColors.riceRipe, 1.6, true));
    _layer(canvas, 1.02, (c) => _terrace(c, _terrace3, OpeningColors.riceDeep, 3.1, true));
    _Cart(t).paint(canvas);
    _layer(canvas, 1.12, _nearRice);
    _bunting(canvas, const Offset(-20, 64), const Offset(_w + 20, 108), 40, 1.25, 0);
    _bunting(canvas, const Offset(-20, 132), const Offset(_w + 20, 86), 30, 1.4, 2.1);
    _veil(canvas);
  }

  /// A layer springing up from below the page.
  void _layer(Canvas canvas, double start, void Function(Canvas) draw) {
    final p = _pop(t, start);
    if (p <= 0) return;
    canvas.save();
    canvas.translate(0, 240 * (1 - p));
    draw(canvas);
    canvas.restore();
  }

  /// The launch screen's navy, then the morning sky opening out from the sun.
  void _sky(Canvas canvas) {
    const stage = Rect.fromLTWH(0, 0, _w, _h);
    canvas.drawRect(stage, Paint()..color = OpeningColors.navy);
    final reveal = 900 * _ioC(_seg(t, .12, .85));
    if (reveal > 0) {
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: _sunC, radius: reveal)));
      canvas.drawRect(
        stage,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [OpeningColors.skyTop, OpeningColors.skyLow],
            stops: const [.05, .62],
          ).createShader(stage),
      );
      canvas.restore();
    }

    // The sun: a gold dot first, then its paper rays fanning out, turning.
    final sr = 40 * _oB(_seg(t, 0, .45));
    if (sr <= 0) return;
    final rays = _oC(_seg(t, .4, 1.1));
    if (rays > 0) {
      const n = 16;
      final ray = Paint()..color = OpeningColors.sunRay;
      for (var i = 0; i < n; i++) {
        final a = i / n * math.pi * 2 + t * .25;
        final r0 = sr + 6, r1 = sr + 6 + (i.isEven ? 26 : 16) * rays;
        final path = Path()
          ..moveTo(_sunC.dx + math.cos(a - .09) * r0, _sunC.dy + math.sin(a - .09) * r0)
          ..lineTo(_sunC.dx + math.cos(a) * r1, _sunC.dy + math.sin(a) * r1)
          ..lineTo(_sunC.dx + math.cos(a + .09) * r0, _sunC.dy + math.sin(a + .09) * r0)
          ..close();
        canvas.drawPath(path, ray);
      }
    }
    _paper(canvas, Path()..addOval(Rect.fromCircle(center: _sunC, radius: sr)), OpeningColors.sun);
  }

  /// Two paper clouds, drifting.
  void _clouds(Canvas canvas) {
    for (final (c, s, start, drift) in const [(Offset(70, 196), 1.0, .55, 7.0), (Offset(300, 300), .75, .7, -5.0)]) {
      final p = _oB(_seg(t, start, start + .5));
      if (p <= 0) continue;
      canvas.save();
      canvas.translate(c.dx + drift * t, c.dy);
      canvas.scale(s * p);
      final cloud = Path()
        ..addOval(Rect.fromCircle(center: const Offset(-22, 4), radius: 16))
        ..addOval(Rect.fromCircle(center: const Offset(0, -6), radius: 22))
        ..addOval(Rect.fromCircle(center: const Offset(24, 4), radius: 15))
        ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-38, 2, 40, 20), const Radius.circular(9)));
      _paper(canvas, Path.combine(PathOperation.union, cloud, Path()), OpeningColors.paper, lift: .8);
      canvas.restore();
    }
  }

  void _ridge(Canvas canvas) {
    final path = Path()
      ..moveTo(-40, 520)
      ..lineTo(-40, 424)
      ..cubicTo(20, 396, 60, 404, 96, 420)
      ..cubicTo(140, 438, 200, 410, 250, 396)
      ..cubicTo(300, 384, 340, 402, _w + 40, 412)
      ..lineTo(_w + 40, 520)
      ..close();
    _paper(canvas, path, OpeningColors.ridgeFar);
  }

  /// Mount Iriga: a broad cone whose top is broken open, the breach its old
  /// collapse left (the slide that dammed Lake Buhi).
  void _mountain(Canvas canvas) {
    final body = Path()
      ..moveTo(-30, 500)
      ..cubicTo(60, 440, 116, 330, 142, 270)
      ..lineTo(150, 262)
      ..cubicTo(158, 272, 166, 288, 174, 294)
      ..cubicTo(182, 288, 190, 274, 198, 266)
      ..lineTo(206, 272)
      ..cubicTo(232, 330, 300, 440, _w + 40, 492)
      ..lineTo(_w + 40, 520)
      ..lineTo(-30, 520)
      ..close();
    _paper(canvas, body, OpeningColors.mountain);
    final breach = Path()
      ..moveTo(150, 262)
      ..cubicTo(158, 272, 166, 288, 174, 294)
      ..cubicTo(182, 288, 190, 274, 198, 266)
      ..cubicTo(204, 300, 200, 336, 186, 360)
      ..cubicTo(170, 346, 150, 322, 146, 300)
      ..close();
    _paper(canvas, breach, OpeningColors.crater, lift: .5);
    // Ridges cut into the flanks.
    final ridge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: .18);
    for (final (a, c, b) in const [
      (Offset(142, 276), Offset(112, 360), Offset(60, 452)),
      (Offset(206, 276), Offset(236, 360), Offset(300, 450)),
      (Offset(186, 362), Offset(196, 400), Offset(214, 440)),
    ]) {
      canvas.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy), ridge);
    }
  }

  /// Lake Buhi, its paper ripples sliding to and fro.
  void _lake(Canvas canvas) {
    _paper(canvas, _strip(_lakeTop, 2.5, 12, 0, bottom: 560), OpeningColors.lake);
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = OpeningColors.lakeLight;
    for (final (y, x0, len, ph) in const [(494.0, 30.0, 70.0, 0.0), (506.0, 200.0, 90.0, 1.7), (500.0, 120.0, 40.0, 3.1)]) {
      final dx = math.sin(t * 1.6 + ph) * 10;
      final path = Path()..moveTo(x0 + dx, y);
      for (var x = 0.0; x <= len; x += 4) {
        path.lineTo(x0 + dx + x, y + 1.6 * math.sin(x / 5 + t * 4 + ph));
      }
      canvas.drawPath(path, wave);
    }
  }

  /// Sinarapan leaping from the lake, each in an arc with a splash at either
  /// end; a second school follows the first.
  void _fish(Canvas canvas) {
    for (final (start, x0, dir) in const [
      (1.2, 52.0, 1.0),
      (1.38, 250.0, -1.0),
      (1.6, 120.0, 1.0),
      (1.82, 300.0, -1.0),
      (2.5, 80.0, 1.0),
      (2.75, 220.0, -1.0),
      (3.0, 150.0, 1.0),
    ]) {
      final p = _seg(t, start, start + .62);
      if (p <= 0 || p >= 1) {
        continue;
      }
      const surface = _lakeTop + 8, reach = 46.0, height = 54.0;
      final x = x0 + dir * reach * p, y = surface - height * math.sin(math.pi * p);
      final angle = math.atan2(-height * math.pi * math.cos(math.pi * p), dir * reach);
      // Splashes where it leaves the water and where it returns.
      for (final (q, sx) in [(p, x0), (p - .82, x0 + dir * reach)]) {
        if (q < 0 || q > .22) continue;
        final k = q / .22;
        for (var i = -2; i <= 2; i++) {
          canvas.drawCircle(
            Offset(sx + i * 5 * (1 + k), surface - 10 * math.sin(math.pi * k) * (1 - i.abs() * .25)),
            1.6 * (1 - k),
            Paint()..color = _a(OpeningColors.lakeLight, 1 - k),
          );
        }
      }
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle);
      if (dir < 0) canvas.scale(1, -1);
      final body = Path()..addOval(Rect.fromCenter(center: Offset.zero, width: 18, height: 6.5));
      final tail = Path()
        ..moveTo(-7, 0)
        ..lineTo(-13, -4.5)
        ..lineTo(-12, 0)
        ..lineTo(-13, 4.5)
        ..close();
      _paper(canvas, Path.combine(PathOperation.union, body, tail), OpeningColors.fish, lift: .4);
      canvas.drawLine(const Offset(-6, .5), const Offset(7, .5), Paint()
        ..color = OpeningColors.fishStripe
        ..strokeWidth = 1.1);
      canvas.drawCircle(const Offset(6, -1), .9, Paint()..color = OpeningColors.ink);
      canvas.restore();
    }
  }

  /// A rice terrace: a wavy paper strip with rows of stalks cut into it and,
  /// on the ripe ones, the drooping heads of grain.
  void _terrace(Canvas canvas, double top, Color color, double phase, bool ripe) {
    _paper(canvas, _strip(top, 4, 30, phase), color);
    final stalk = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = OpeningColors.riceStalk.withValues(alpha: .38);
    for (var row = 0; row < 2; row++) {
      final y = top + 16 + row * 18;
      for (var x = 6.0 + row * 9; x < _w; x += 18) {
        final sway = math.sin(t * 2.4 + x / 40 + phase) * 1.6;
        final base = Offset(x, y + 4 * math.sin(x / 30 + phase));
        canvas.drawLine(base, base + Offset(-4 + sway, -8), stalk);
        canvas.drawLine(base, base + Offset(4 + sway, -8), stalk);
        if (ripe) {
          canvas.drawCircle(base + Offset(5 + sway, -9), 1.6, Paint()..color = OpeningColors.paper.withValues(alpha: .55));
        }
      }
    }
  }

  /// The foreground: a last green terrace with tall rice standing in it.
  void _nearRice(Canvas canvas) {
    _paper(canvas, _strip(_near, 5, 22, .6), OpeningColors.riceNear, lift: 1.4);
    final blade = Paint()..color = OpeningColors.riceYoung;
    final head = Paint()..color = OpeningColors.riceRipe;
    for (var x = 14.0; x < _w; x += 38) {
      final sway = math.sin(t * 2 + x / 50) * 3;
      final base = Offset(x, _near + 30);
      for (final (lean, h) in const [(-10.0, 44.0), (2.0, 58.0), (12.0, 40.0)]) {
        final tip = base + Offset(lean + sway, -h);
        final path = Path()
          ..moveTo(base.dx - 2, base.dy)
          ..quadraticBezierTo(base.dx + lean * .3, base.dy - h * .6, tip.dx, tip.dy)
          ..quadraticBezierTo(base.dx + lean * .3 + 2, base.dy - h * .6, base.dx + 2, base.dy)
          ..close();
        canvas.drawPath(path, blade);
      }
      // A ripe head nodding over the leaves.
      final stem = base + Offset(4 + sway, -62);
      for (var i = 0; i < 5; i++) {
        canvas.drawOval(Rect.fromCenter(center: stem + Offset(4.0 + i * 3.2, i * 4.2), width: 4.4, height: 3), head);
      }
    }
  }

  /// A string of festival flags, dropping in from above and swinging.
  void _bunting(Canvas canvas, Offset a, Offset b, double sag, double start, double phase) {
    final p = _oB(_seg(t, start, start + .7));
    if (p <= 0) return;
    final drop = -220 * (1 - p);
    Offset at(double u) => Offset(_lerp(a.dx, b.dx, u), _lerp(a.dy, b.dy, u) + sag * 4 * u * (1 - u) + drop);

    final string = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 40; i++) {
      final q = at(i / 40);
      string.lineTo(q.dx, q.dy);
    }
    canvas.drawPath(
      string,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = OpeningColors.woodDark.withValues(alpha: .7),
    );
    const n = 17;
    final settle = math.exp(-3 * math.max(0, t - start - .5));
    for (var i = 1; i < n; i++) {
      final anchor = at(i / n);
      final swing = math.sin(t * 3.2 + i * .9 + phase) * (.07 + .35 * settle);
      canvas.save();
      canvas.translate(anchor.dx, anchor.dy);
      canvas.rotate(swing);
      final flag = Path()
        ..moveTo(-7, 0)
        ..lineTo(7, 0)
        ..lineTo(0, 17)
        ..close();
      _paper(canvas, flag, _flagColors[(i + phase.round()) % _flagColors.length], lift: .5);
      canvas.restore();
    }
  }

  /// The morning softens behind the seal, the name and the motto.
  void _veil(Canvas canvas) {
    final v = _seg(t, 2.95, 3.5);
    if (v <= 0) return;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _w, _h),
      Paint()
        ..shader = RadialGradient(
          colors: [
            OpeningColors.paper.withValues(alpha: .93 * v),
            OpeningColors.paper.withValues(alpha: .8 * v),
            OpeningColors.paper.withValues(alpha: 0),
          ],
          stops: const [0, .55, 1],
        ).createShader(Rect.fromCircle(center: const Offset(_w / 2, 370), radius: 340)),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// The Tinagba cart: a carabao pulling the harvest under an arch of flags.

class _Cart {
  _Cart(this.t);

  final double t;

  /// The ground the wheels and hooves stand on, a little into the near
  /// terrace so it hides their feet.
  static const _ground = _near + 8;
  static const _scale = .85;

  void paint(Canvas canvas) {
    final go = _oC(_seg(t, 1.45, 3.0));
    if (go <= 0) return;
    // The carabao's shoulder, from off the page to just right of centre.
    final x = _lerp(-90, 218, go);
    final travelled = (x + 90) / _scale;
    final walking = go < 1;
    final step = travelled / 9;
    final bob = walking ? math.sin(step * 2) * 1.2 : 0.0;

    canvas.save();
    canvas.translate(x, _ground);
    canvas.scale(_scale);
    _cart(canvas, travelled, bob);
    _carabao(canvas, step, bob, walking);
    canvas.restore();
  }

  void _cart(Canvas canvas, double travelled, double bob) {
    // The shaft, from the cart to the yoke.
    canvas.drawLine(
      Offset(-64, -46 + bob * .5),
      Offset(18, -60 + bob),
      Paint()
        ..color = OpeningColors.woodDark
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );

    canvas.save();
    canvas.translate(0, bob * .4);
    // The harvest: rice sheaves, leaves and fruit heaped in the bed.
    final heap = Path()
      ..moveTo(-152, -78)
      ..quadraticBezierTo(-140, -118, -110, -112)
      ..quadraticBezierTo(-88, -128, -70, -100)
      ..quadraticBezierTo(-60, -92, -62, -78)
      ..close();
    _paper(canvas, heap, OpeningColors.riceNear, lift: .6);
    final straw = Paint()
      ..color = OpeningColors.riceDeep
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final (cx, cy, r) in const [(-136.0, -96.0, 12.0), (-110.0, -104.0, 13.0), (-86.0, -98.0, 11.0)]) {
      // The sheaf's heads, fanned out above its tie.
      for (var i = -2; i <= 2; i++) {
        final sway = math.sin(t * 3 + cx + i) * 1.2;
        canvas.drawLine(Offset(cx + i * 1.5, cy - r * .6), Offset(cx + i * 4.5 + sway, cy - r * 1.7), straw);
      }
      final sheaf = Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: r * 1.3, height: r * 2.2));
      _paper(canvas, sheaf, OpeningColors.riceRipe, lift: .5);
      canvas.drawLine(Offset(cx - r * .5, cy + 2), Offset(cx + r * .5, cy + 2), Paint()
        ..color = OpeningColors.riceStalk
        ..strokeWidth = 1.6);
    }
    for (final (cx, cy, c) in const [
      (-148.0, -84.0, OpeningColors.flagRed),
      (-124.0, -82.0, OpeningColors.sun),
      (-98.0, -84.0, OpeningColors.flagRed),
      (-74.0, -84.0, OpeningColors.sun),
    ]) {
      _paper(canvas, Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: 6)), c, lift: .4);
    }

    // The bed, its slats, and the arch of flags over it.
    _paper(canvas, Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-162, -80, -54, -42), const Radius.circular(4))), OpeningColors.wood);
    final slat = Paint()
      ..color = OpeningColors.woodDark.withValues(alpha: .5)
      ..strokeWidth = 1.2;
    for (final y in const [-68.0, -55.0]) {
      canvas.drawLine(Offset(-160, y), Offset(-56, y), slat);
    }
    final arch = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = OpeningColors.woodDark;
    canvas.drawPath(
      Path()
        ..moveTo(-158, -80)
        ..cubicTo(-158, -150, -58, -150, -58, -80),
      arch,
    );
    for (var i = 0; i < 7; i++) {
      final u = (i + .5) / 7;
      final p = _bez(const Offset(-158, -80), const Offset(-158, -150), const Offset(-58, -150), const Offset(-58, -80), u);
      final swing = math.sin(t * 4 + i) * .15;
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(swing);
      _paper(canvas, Path()..moveTo(-4.5, 0)..lineTo(4.5, 0)..lineTo(0, 10)..close(), _flagColors[i % 4], lift: .3);
      canvas.restore();
    }
    canvas.restore();

    // The wheel, turning as the cart goes.
    const hub = Offset(-108, -34), r = 34.0;
    final spin = travelled / r;
    canvas.drawCircle(hub + const Offset(0, 3), r, Paint()
      ..color = OpeningColors.paperShadow.withValues(alpha: .2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    final spoke = Paint()
      ..color = OpeningColors.wood
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = spin + i * math.pi / 4;
      canvas.drawLine(hub, hub + Offset(math.cos(a), math.sin(a)) * (r - 3), spoke);
    }
    canvas.drawCircle(hub, r - 2, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = OpeningColors.woodDark);
    canvas.drawCircle(hub, 6, Paint()..color = OpeningColors.woodDark);
    canvas.drawCircle(hub, 2.4, Paint()..color = OpeningColors.sun);
  }

  /// The carabao, side on and facing the way it walks: its legs stepping,
  /// head nodding, tail swishing, and the great swept-back horns.
  void _carabao(Canvas canvas, double step, double bob, bool walking) {
    final legPaint = Paint()..color = OpeningColors.carabao;
    for (final (lx, ph, far) in const [(-28.0, 0.0, true), (24.0, math.pi, true), (-18.0, math.pi, false), (34.0, 0.0, false)]) {
      final swing = walking ? math.sin(step + ph) * .38 : 0.0;
      canvas.save();
      canvas.translate(lx, -34 + bob);
      canvas.rotate(swing);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTRB(-3.6, 0, 3.6, 36), const Radius.circular(3)),
        far ? (Paint()..color = OpeningColors.carabao.withValues(alpha: .75)) : legPaint,
      );
      canvas.restore();
    }

    canvas.save();
    canvas.translate(0, bob);
    // The tail.
    final tail = walking ? math.sin(step * 1.3) * .3 : math.sin(t * 2) * .2;
    canvas.save();
    canvas.translate(-40, -60);
    canvas.rotate(.5 + tail);
    canvas.drawLine(Offset.zero, const Offset(-2, 24), Paint()
      ..color = OpeningColors.carabao
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-2, 26), width: 5, height: 8), Paint()..color = OpeningColors.ink);
    canvas.restore();

    final body = Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-44, -74, 44, -30), const Radius.circular(20)));
    final hump = Path()..addOval(Rect.fromCenter(center: const Offset(18, -70), width: 46, height: 22));
    _paper(canvas, Path.combine(PathOperation.union, body, hump), OpeningColors.carabao);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-4, -40), width: 60, height: 10), Paint()..color = OpeningColors.carabaoLight.withValues(alpha: .5));

    // A garland of flowers at the neck, for the festival.
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(36 + i * 1.5, -66 + i * 7), 3.2, Paint()..color = i.isEven ? OpeningColors.flagRed : OpeningColors.sun);
    }

    // The head, nodding with each step.
    final nod = walking ? math.sin(step * 2 + .6) * .06 : math.sin(t * 1.5) * .03;
    canvas.save();
    canvas.translate(46, -60);
    canvas.rotate(nod);
    final head = Path()
      ..moveTo(-6, -10)
      ..quadraticBezierTo(14, -16, 26, -2)
      ..quadraticBezierTo(32, 10, 22, 16)
      ..quadraticBezierTo(6, 18, -4, 8)
      ..close();
    _paper(canvas, head, OpeningColors.carabao);
    canvas.drawOval(Rect.fromCenter(center: const Offset(24, 8), width: 13, height: 11), Paint()..color = OpeningColors.carabaoLight);
    canvas.drawCircle(const Offset(26, 7), 1.3, Paint()..color = OpeningColors.ink);
    canvas.drawCircle(const Offset(10, -4), 1.8, Paint()..color = OpeningColors.ink);
    canvas.drawOval(Rect.fromCenter(center: const Offset(-2, -6), width: 8, height: 4), Paint()..color = OpeningColors.carabao);
    // The horns: two crescents swept back over the neck.
    for (final (dx, alpha) in const [(4.0, .8), (0.0, 1.0)]) {
      final horn = Path()
        ..moveTo(dx + 2, -12)
        ..quadraticBezierTo(dx - 4, -46, dx - 44, -36)
        ..quadraticBezierTo(dx - 12, -34, dx + 10, -9)
        ..close();
      _paper(canvas, horn, OpeningColors.horn.withValues(alpha: alpha), lift: .5);
    }
    canvas.restore();
    canvas.restore();
  }

  static Offset _bez(Offset a, Offset b, Offset c, Offset d, double u) {
    final v = 1 - u;
    return a * (v * v * v) + b * (3 * v * v * u) + c * (3 * v * u * u) + d * (u * u * u);
  }
}

// ---------------------------------------------------------------------------
// The rosette the seal lands on, and the confetti.

class _RosettePainter extends CustomPainter {
  _RosettePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = _oB(_seg(t, 3.0, 3.5));
    if (p <= 0) return;
    canvas.save();
    canvas.translate(_sealC.dx, _sealC.dy + math.sin((t - 3.8) * 2.2) * 2.5 * _seg(t, 3.8, 4.3));
    canvas.scale(p);
    canvas.rotate((1 - _cl(p)) * -1.4);

    // A paper sunburst behind it, turning slowly.
    const n = 24;
    final burst = Paint()..color = OpeningColors.sunRay.withValues(alpha: .55);
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2 + t * .12;
      final len = i.isEven ? 168.0 : 146.0;
      canvas.drawPath(
        Path()
          ..moveTo(math.cos(a - .06) * 110, math.sin(a - .06) * 110)
          ..lineTo(math.cos(a) * len, math.sin(a) * len)
          ..lineTo(math.cos(a + .06) * 110, math.sin(a + .06) * 110)
          ..close(),
        burst,
      );
    }

    // The rosette: a scalloped paper medallion with a gold ring.
    final rosette = Path();
    for (var i = 0; i <= 336; i++) {
      final a = i / 336 * math.pi * 2;
      final r = 124 + 6 * math.cos(28 * a);
      final q = Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? rosette.moveTo(q.dx, q.dy) : rosette.lineTo(q.dx, q.dy);
    }
    rosette.close();
    _paper(canvas, rosette, OpeningColors.paper, lift: 1.6);
    canvas.drawCircle(Offset.zero, 112, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = OpeningColors.gold);
    canvas.drawCircle(Offset.zero, 106, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = OpeningColors.mottoInk.withValues(alpha: .4));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RosettePainter old) => old.t != t;
}

class _Piece {
  const _Piece(this.vx, this.vy, this.spin, this.flutter, this.w, this.color);
  final double vx, vy, spin, flutter, w;
  final Color color;
}

final List<_Piece> _confetti = () {
  final rnd = _Rnd();
  return [
    for (var i = 0; i < 48; i++)
      () {
        final a = -math.pi * (.08 + .84 * rnd.next());
        final speed = 150 + rnd.next() * 170;
        return _Piece(
          math.cos(a) * speed,
          math.sin(a) * speed,
          (rnd.next() - .5) * 10,
          6 + rnd.next() * 8,
          3 + rnd.next() * 2.5,
          _flagColors[i % 4],
        );
      }(),
  ];
}();

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t);

  final double t;

  static const _start = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    final a = t - _start;
    final fade = 1 - _seg(t, 4.4, 4.9);
    if (a <= 0 || fade <= 0) return;
    for (final c in _confetti) {
      // Thrown out, slowed by the air, falling.
      final drag = (1 - math.exp(-2.2 * a)) / 2.2;
      final pos = _sealC + Offset(c.vx * drag, c.vy * drag + 160 * a * a);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(c.spin * a);
      canvas.scale(math.cos(c.flutter * a), 1);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: c.w, height: c.w * 1.8), Paint()..color = _a(c.color, fade));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
