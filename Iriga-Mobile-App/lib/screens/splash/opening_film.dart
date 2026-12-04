import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../theme/opening_colors.dart';
import '../../widgets/seal_badge.dart';

/// The opening film, played by [SplashScreen] before the welcome pages:
/// "Sumagang", a sunrise over Lake Buhi (2026-12-04).
///
/// Iriga's motto, on its seal, is *I-raga sa Sumagang*: "there is land at
/// Sumagang". Sumagang is the old name of Mount Iriga (Mount Asog) and means
/// "sunrise"; the city's name is said to come from the same words, from the
/// flooded Bua settlement that moved to the high ground at the mountain's
/// foot. The film tells that in one continuous shot, drawn for a 360 x 760
/// phone and scaled to cover any screen:
///
/// * 0 - 0.8 s: before dawn, a drop falls into Lake Buhi.
/// * 0.4 - 1.9 s: the sun rises, and Mount Iriga rises out of the water in
///   front of it, its breached crater lit gold along the rim, its reflection
///   and the sun's road laid on the lake.
/// * 1.0 - 2.7 s: a school of sinarapan, Lake Buhi's tiny fish, glints across
///   the water.
/// * 1.85 - 2.8 s: rice for the Tinagba harvest and a coconut palm grow in the
///   foreground, as the mountain turns green in the daylight.
/// * 2.85 - 4.0 s: mountain, rice and palm glide into their places on the
///   seal (which carries all three) as a ripple opens it.
/// * 4.0 - 5.0 s: the seal lifts, a gold flare draws the motto's rules, and
///   the name and the motto rise.
///
/// The lake is a fragment shader (shaders/opening_sea.frag); where shaders
/// cannot load it is a still gradient. Everything else is painted here. The
/// seal is a widget, the welcome pages' [SealBadge], so it can fly into their
/// header when the film hands over.
class OpeningFilm extends StatefulWidget {
  const OpeningFilm({super.key, required this.time});

  /// Seconds into the film. Past [end] only the lake keeps moving.
  final double time;

  /// The film's length: the name and motto are fully in.
  static const end = 5.0;

  /// The name, and the city's motto from its seal.
  static const title = 'LUNGSOD NG IRIGA';
  static const tagline = 'I-RAGA SA SUMAGANG';

  /// Starts loading the lake's shader, so the first frames have it.
  static Future<void> preload() => _FilmAssets.load();

  @override
  State<OpeningFilm> createState() => _OpeningFilmState();
}

class _OpeningFilmState extends State<OpeningFilm> {
  @override
  void initState() {
    super.initState();
    if (!_FilmAssets.ready) {
      unawaited(_FilmAssets.load().then((_) {
        if (mounted) setState(() {});
      }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.time;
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

        final seal = _SealGeom.at(t);
        final k = _zoom(t);
        final sealCy = _cy + k * (seal.y - _cy);
        final sealR = seal.r * k;

        final tp = _oC(_seg(t, 4.15, 4.7));
        final gp = _oC(_seg(t, 4.3, 4.85));

        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _LakePainter(t, scale, offset)),
            design(CustomPaint(painter: _DawnPainter(t))),
            design(CustomPaint(painter: _FilmPainter(t))),
            design(
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: _cx - sealR,
                    top: sealCy - sealR,
                    width: sealR * 2,
                    height: sealR * 2,
                    child: Opacity(
                      opacity: seal.a,
                      alwaysIncludeSemantics: true,
                      child: ClipPath(
                        clipper: _RippleClipper(seal.rr, t),
                        child: Hero(
                          tag: irigaSealHeroTag,
                          flightShuttleBuilder: sealFlightShuttle,
                          child: SealBadge(shadow: seal.rr, semanticLabel: 'Official seal of the City of Iriga'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            design(CustomPaint(painter: _LightPainter(t))),
            design(
              Stack(
                children: [
                  Positioned(
                    left: 15,
                    width: _w - 30,
                    top: 432 + 14 * (1 - tp),
                    child: Opacity(
                      opacity: tp,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          OpeningFilm.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.openingTitle.copyWith(
                            shadows: [Shadow(color: OpeningColors.textShade.withValues(alpha: 0.85), blurRadius: 14, offset: const Offset(0, 2))],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    width: _w,
                    top: 474 + 12 * (1 - gp),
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
                                  shadows: [Shadow(color: OpeningColors.textShade.withValues(alpha: 0.95), blurRadius: 10, offset: const Offset(0, 1))],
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
        );
      },
    );
  }
}

/// One of the gold rules either side of the motto, drawn out from the text.
class _Rule extends StatelessWidget {
  const _Rule({required this.grow, required this.from});

  final double grow;
  final Alignment from;

  @override
  Widget build(BuildContext context) => Transform.scale(
    scaleX: grow,
    alignment: from,
    child: Container(width: 26, height: 1.5, color: OpeningColors.gold),
  );
}

// ---------------------------------------------------------------------------
// The film's clock: timings and easings.

const _w = 360.0, _h = 760.0;
const _hor = 440.0, _imp = 488.0, _cx = 180.0, _cy = 330.0;

double _cl(double x) => x.clamp(0.0, 1.0);
double _seg(double t, double a, double b) => _cl((t - a) / (b - a));
double _lerp(double a, double b, double p) => a + (b - a) * p;
double _oC(double p) => 1 - math.pow(1 - p, 3).toDouble();
double _oQ(double p) => 1 - math.pow(1 - p, 5).toDouble();
double _ioC(double p) => p < .5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3) / 2;
double _iQ(double p) => p * p;

/// The swell the rising mountain pushes across the lake, left to right.
double _swellX(double t) => _lerp(-30, 470, _ioC(_seg(t, .7, 2.0)));

/// The whole scene breathes in, very slightly, and back by 4.2 s.
double _zoom(double t) => 1 + .045 * math.sin(math.pi * _seg(t, 0, 4.2));

/// How far day has come: the mountain's night blue turns to green.
double _day(double t) => _seg(t, .9, 2.4);

/// How far mountain, rice and palm have glided into the seal.
double _gather(double t) => _ioC(_seg(t, 2.85, 3.45));

/// The seal's centre height, radius, how far its ripple has opened, and
/// opacity, at [t].
class _SealGeom {
  const _SealGeom(this.y, this.r, this.rr, this.a);

  factory _SealGeom.at(double t) {
    final u = _ioC(_seg(t, 4.0, 4.6));
    final s = .92 + .08 * _oQ(_seg(t, 3.0, 3.9));
    return _SealGeom(_cy - 40 * u, 115 * s, _oC(_seg(t, 3.0, 3.65)), _seg(t, 3.0, 3.1));
  }

  final double y, r, rr, a;
}

/// Seeded randomness, so the drop's crown and the school of fish fall the
/// same way every time.
class _Rnd {
  int _seed = 7;
  double next() {
    _seed = _seed * 16807 % 2147483647;
    return _seed / 2147483647;
  }
}

class _Crown {
  const _Crown(this.vx, this.vy, this.r);
  final double vx, vy, r;
}

/// One sinarapan: where it swims in the school, its own wiggle, its size.
class _Fish {
  const _Fish(this.dx, this.dy, this.ph, this.len);
  final double dx, dy, ph, len;
}

final ({List<_Crown> crown, List<_Fish> school}) _particles = () {
  final rnd = _Rnd();
  final crown = <_Crown>[];
  for (var i = 0; i < 9; i++) {
    final vx = (-1 + 2 * i / 8) * 62 * (.7 + rnd.next() * .5);
    final vy = -(70 + rnd.next() * 60);
    final r = 1 + rnd.next() * 1.1;
    crown.add(_Crown(vx, vy, r));
  }
  final school = <_Fish>[];
  for (var i = 0; i < 34; i++) {
    // A loose teardrop: dense at the head, trailing out behind.
    final back = rnd.next();
    final dx = -back * back * 90 + rnd.next() * 14;
    final dy = (rnd.next() - .5) * (14 + 30 * back);
    school.add(_Fish(dx, dy, rnd.next() * math.pi * 2, 5 + rnd.next() * 3));
  }
  return (crown: crown, school: school);
}();

// ---------------------------------------------------------------------------
// The lake's shader, loaded once.

class _FilmAssets {
  static ui.FragmentProgram? lake;
  static bool ready = false;
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    try {
      lake = await ui.FragmentProgram.fromAsset('shaders/opening_sea.frag');
    } catch (_) {
      // The still lake stands in.
    }
    ready = true;
  }
}

// ---------------------------------------------------------------------------
// Lake Buhi: a shader over the whole screen, mapped onto the design space.

class _LakePainter extends CustomPainter {
  _LakePainter(this.t, this.scale, this.offset);

  final double t, scale;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final a = _seg(t, 0, .8);
    final swA = .6 * _seg(t, .7, .95) * (1 - _seg(t, 1.8, 2.3));
    final program = _FilmAssets.lake;
    if (program != null) {
      final shader = program.fragmentShader()
        ..setFloat(0, t)
        ..setFloat(1, a)
        ..setFloat(2, _hor)
        ..setFloat(3, _swellX(t))
        ..setFloat(4, swA)
        ..setFloat(5, 1)
        ..setFloat(6, .5)
        ..setFloat(7, scale)
        ..setFloat(8, offset.dx)
        ..setFloat(9, offset.dy);
      canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
      return;
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = OpeningColors.navy);
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
    canvas.drawRect(
      const Rect.fromLTRB(-2000, _hor, 2360, 2000),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, _hor), const Offset(0, _h), [
          OpeningColors.seaFallbackTop.withValues(alpha: a),
          OpeningColors.seaFallbackDeep.withValues(alpha: a),
        ]),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LakePainter old) => old.t != t || old.scale != scale || old.offset != offset;
}

// ---------------------------------------------------------------------------
// Sumagang: the dawn sky, the sun, and Mount Iriga rising out of the lake.

Color _cloud(double a) => OpeningColors.cloud.withValues(alpha: _cl(a));
Color _gold(double a) => OpeningColors.gold.withValues(alpha: _cl(a));

/// Mount Iriga in its own space: the foot of its slopes on the waterline at
/// y = 0, the summit about 142 up. The cone's top is broken open on one side,
/// the great breach its collapse left (the slide that dammed Lake Buhi).
final Path _mountain = Path()
  ..moveTo(-240, 0)
  ..cubicTo(-150, -18, -72, -88, -30, -136)
  ..lineTo(-22, -142)
  ..cubicTo(-14, -132, -6, -114, 2, -107)
  ..cubicTo(10, -113, 18, -125, 26, -133)
  ..lineTo(33, -130)
  ..cubicTo(72, -92, 150, -20, 250, 0)
  ..close();

/// The breach's inner face, falling away from the broken rim.
final Path _breach = Path()
  ..moveTo(-22, -142)
  ..cubicTo(-14, -132, -6, -114, 2, -107)
  ..cubicTo(10, -113, 18, -125, 26, -133)
  ..cubicTo(36, -104, 40, -76, 30, -52)
  ..cubicTo(12, -64, -10, -70, -26, -88)
  ..cubicTo(-30, -108, -28, -126, -22, -142)
  ..close();

/// The sunlit edge: the rim and the flank facing the sun.
final Path _rimLight = Path()
  ..moveTo(-22, -142)
  ..cubicTo(-14, -132, -6, -114, 2, -107)
  ..cubicTo(10, -113, 18, -125, 26, -133)
  ..lineTo(33, -130)
  ..cubicTo(72, -92, 150, -20, 250, 0);

/// Ridges running down the flanks.
const _ridges = [
  (Offset(-22, -142), Offset(-52, -80), Offset(-110, -10)),
  (Offset(33, -130), Offset(64, -70), Offset(118, -8)),
  (Offset(30, -52), Offset(36, -28), Offset(52, -4)),
];

class _DawnPainter extends CustomPainter {
  _DawnPainter(this.t);

  final double t;

  /// Where the sun is, in the mountain's space: it climbs from behind the
  /// right shoulder.
  Offset get _sun => Offset(_lerp(78, 58, _oC(_seg(t, .4, 2.2))), _lerp(30, -196, _oC(_seg(t, .4, 2.2))));

  @override
  void paint(Canvas canvas, Size size) {
    final k = _zoom(t);
    canvas.save();
    canvas.translate(_cx, _cy);
    canvas.scale(k);
    canvas.translate(-_cx, -_cy);
    _sky(canvas);
    _mount(canvas);
    canvas.restore();
  }

  /// The sky warms from the horizon up as the sun comes, then settles back a
  /// little so the seal reads against it.
  void _sky(Canvas canvas) {
    final warm = _seg(t, .2, 1.6) * (1 - .45 * _seg(t, 2.8, 3.8));
    if (warm <= 0) return;
    canvas.drawRect(
      const Rect.fromLTRB(-200, 0, 560, _hor),
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, 120), const Offset(0, _hor), [
          OpeningColors.dawnHigh.withValues(alpha: 0),
          OpeningColors.dawnHigh.withValues(alpha: .35 * warm),
          OpeningColors.dawnLow.withValues(alpha: .55 * warm),
        ], const [0, .6, 1]),
    );
  }

  void _mount(Canvas canvas) {
    final rise = _oC(_seg(t, .35, 1.7));
    final g = _gather(t);
    final fade = _seg(t, .3, .75) * (1 - _seg(t, 3.1, 3.45));
    if (fade <= 0) return;
    final day = _day(t);
    final sun = _sun;
    final glow = _seg(t, .4, 1.4) * (1 - .5 * _seg(t, 2.8, 3.6)) * (1 - g);

    // The mountain's base: on the waterline, then gliding onto the seal's
    // own mountain, lower left of its obelisk.
    final base = Offset(_lerp(_cx, 158, g), _lerp(_hor, 352, g));
    final s = _lerp(1, .21, g);

    // Above the water, the mountain's world; drawn about its base.
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(s);
    // Only what has risen above the water shows, until it lifts off.
    canvas.clipRect(Rect.fromLTRB(-400, -800, 400, _lerp(0, 400, g)));

    // The sun and its halo, behind the mountain.
    if (glow > 0) {
      canvas.drawCircle(
        sun,
        170,
        Paint()
          ..shader = ui.Gradient.radial(sun, 170, [
            OpeningColors.flareCore.withValues(alpha: .55 * glow),
            _gold(.28 * glow),
            _gold(0),
          ], const [0, .3, 1]),
      );
      _rays(canvas, sun, glow);
      canvas.drawCircle(
        sun,
        19,
        Paint()
          ..shader = ui.Gradient.radial(sun, 19, [
            OpeningColors.flareCore.withValues(alpha: glow),
            _gold(glow),
          ], const [.55, 1]),
      );
    }

    canvas.translate(0, 170 * (1 - rise));
    canvas.saveLayer(null, Paint()..color = AppColors.surface.withValues(alpha: fade));
    _body(canvas, day, glow, 1);
    canvas.restore();
    canvas.restore();

    // Its reflection, and the sun's road, on the lake.
    final still = fade * (1 - g);
    if (still <= 0) return;
    canvas.save();
    canvas.translate(_cx, _hor);
    canvas.clipRect(const Rect.fromLTRB(-400, 0, 400, 400));
    canvas.save();
    canvas.translate(0, -170 * (1 - rise) * .6);
    canvas.scale(1, -.62);
    canvas.saveLayer(null, Paint()..color = AppColors.surface.withValues(alpha: .32 * still));
    _body(canvas, day, glow, 0);
    canvas.restore();
    canvas.restore();
    if (glow > 0 && sun.dy < -100) {
      final road = glow * _seg(-sun.dy, 100, 170);
      for (var i = 0; i < 16; i++) {
        final y = 4.0 + i * i * .55 + i * 2;
        final wob = math.sin(t * 5 + i * 1.7) * (3 + i * .6);
        final half = (10 + i * 2.6) * (.6 + .4 * math.sin(t * 7 + i));
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(sun.dx * .8 + wob, y), width: half * 2, height: 1.1 + i * .1), const Radius.circular(2)),
          Paint()..color = _gold(road * (.5 - i * .028)),
        );
      }
    }
    canvas.restore();

    // Morning mist along the foot of the mountain.
    final mist = _seg(t, .5, 1.2) * (1 - _seg(t, 2.4, 3.0));
    if (mist > 0) {
      for (final (y, sp, w, a) in const [(_hor - 8, 9.0, 300.0, .22), (_hor - 30, -6.0, 240.0, .14)]) {
        final x = _cx + sp * t;
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(1, .09);
        canvas.drawCircle(
          Offset.zero,
          w / 2,
          Paint()..shader = ui.Gradient.radial(Offset.zero, w / 2, [_cloud(a * mist), _cloud(0)]),
        );
        canvas.restore();
      }
    }
  }

  /// Soft rays fanning out from the sun, turning slowly.
  void _rays(Canvas canvas, Offset sun, double glow) {
    const n = 14;
    final paint = Paint()..color = _gold(.045 * glow);
    for (var i = 0; i < n; i++) {
      final a = i / n * math.pi * 2 + t * .18;
      final len = 150 + 40 * math.sin(i * 2.3);
      final path = Path()
        ..moveTo(sun.dx, sun.dy)
        ..lineTo(sun.dx + math.cos(a - .045) * len, sun.dy + math.sin(a - .045) * len)
        ..lineTo(sun.dx + math.cos(a + .045) * len, sun.dy + math.sin(a + .045) * len)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  /// The mountain itself: night blue turning green with the day, its breach,
  /// its ridges and, once the sun is up, a gold rim.
  void _body(Canvas canvas, double day, double glow, double rim) {
    canvas.drawPath(
      _mountain,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -142), Offset.zero, [
          Color.lerp(OpeningColors.mountainNightTop, OpeningColors.mountainDayTop, day)!,
          Color.lerp(OpeningColors.mountainNightBase, OpeningColors.mountainDayBase, day)!,
        ]),
    );
    canvas.drawPath(
      _breach,
      Paint()
        ..shader = ui.Gradient.linear(const Offset(0, -142), const Offset(0, -52), [
          Color.lerp(OpeningColors.mountainNightBase, OpeningColors.breachDay, day)!.withValues(alpha: .9),
          Color.lerp(OpeningColors.mountainNightBase, OpeningColors.breachDay, day)!.withValues(alpha: 0),
        ]),
    );
    final ridge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = _cloud(.08 + .1 * day);
    for (final (a, c, b) in _ridges) {
      canvas.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy), ridge);
    }
    if (rim > 0 && glow > 0) {
      canvas.drawPath(
        _rimLight,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..shader = ui.Gradient.linear(const Offset(-22, -142), const Offset(250, 0), [
            OpeningColors.flareCore.withValues(alpha: .95 * glow),
            _gold(.7 * glow),
            _gold(0),
          ], const [0, .3, 1]),
      );
    }
  }

  @override
  bool shouldRepaint(_DawnPainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// The foreground: the drop, the sinarapan, the rice and the palm.

class _FilmPainter extends CustomPainter {
  _FilmPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final k = _zoom(t);
    canvas.save();
    canvas.translate(_cx, _cy);
    canvas.scale(k);
    canvas.translate(-_cx, -_cy);
    _drop(canvas);
    _school(canvas);
    _Land(t).paint(canvas);
    canvas.restore();
  }

  void _drop(Canvas canvas) {
    if (t < .5) {
      final f = _iQ(_seg(t, .12, .5)), y = _lerp(70, _imp - 6, f), a = _seg(t, .04, .14);
      // Its reflection rises to meet it.
      final ry = _imp + (_imp - y) * .32, ra = a * .5 * f;
      canvas.save();
      canvas.translate(_cx + math.sin(t * 30) * .6, ry);
      canvas.scale(1, -.55);
      _dropShape(canvas, ra);
      canvas.restore();
      canvas.drawRect(
        Rect.fromLTWH(_cx - .6, y - 30 * f, 1.2, 30 * f),
        Paint()..shader = ui.Gradient.linear(Offset(0, y - 30), Offset(0, y), [_cloud(0), _cloud(.3 * a)]),
      );
      canvas.save();
      canvas.translate(_cx, y);
      canvas.scale(1, 1 + .3 * f);
      _dropShape(canvas, a);
      canvas.restore();
      return;
    }
    final fl = _seg(t, .5, .9);
    if (fl < 1) {
      canvas.save();
      canvas.translate(_cx, _imp);
      canvas.scale(1, .24);
      canvas.drawCircle(
        Offset.zero,
        46,
        Paint()..shader = ui.Gradient.radial(Offset.zero, 46, [_cloud(math.sin(math.pi * fl) * .6), _cloud(0)]),
      );
      canvas.restore();
    }
    final a = t - .5;
    if (a < .55) {
      final paint = Paint()..color = _cloud(.9 * (1 - a / .55));
      for (final c in _particles.crown) {
        final y = _imp + c.vy * a + 230 * a * a;
        if (y > _imp + 1) continue;
        canvas.drawOval(Rect.fromCenter(center: Offset(_cx + c.vx * a, y), width: c.r * 2, height: c.r * 2.6), paint);
      }
    }
    final j = _seg(t, .58, .95);
    if (j > 0 && j < 1) {
      canvas.save();
      canvas.translate(_cx, _imp - 40 * math.sin(math.pi * j));
      canvas.scale(.45);
      _dropShape(canvas, 1 - j * .5);
      canvas.restore();
    }
  }

  void _dropShape(Canvas canvas, double alpha) {
    if (alpha <= 0) return;
    final path = Path()
      ..moveTo(0, -12)
      ..cubicTo(3, -6, 6.5, -1, 6.5, 3)
      ..arcTo(Rect.fromCircle(center: const Offset(0, 3), radius: 6.5), 0, math.pi, false)
      ..cubicTo(-6.5, -1, -3, -6, 0, -12)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(0, 2),
          8,
          [
            OpeningColors.blue.withValues(alpha: .25 * alpha),
            OpeningColors.dropLight.withValues(alpha: .55 * alpha),
            _cloud(.95 * alpha),
          ],
          const [0, .7, 1],
          TileMode.clamp,
          null,
          const Offset(-1, 3),
          1,
        ),
    );
    canvas.save();
    canvas.translate(-2.2, 1);
    canvas.rotate(-.4);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 2.6, height: 4),
      Paint()..color = AppColors.surface.withValues(alpha: .95 * alpha),
    );
    canvas.restore();
  }

  /// A school of sinarapan, the tiny fish Lake Buhi is known for, glinting
  /// in the new light as it sweeps across the water and turns away.
  void _school(Canvas canvas) {
    final p = _seg(t, 1.0, 2.7);
    if (p <= 0 || p >= 1) return;
    final a = _seg(t, 1.0, 1.25) * (1 - _seg(t, 2.35, 2.7));
    // The school's head: across the lake in a shallow arc.
    final u = _ioC(p);
    final head = Offset(_lerp(-20, 410, u), 548 - 34 * math.sin(math.pi * u));
    final dir = math.atan2(-34 * math.pi * math.cos(math.pi * u), 430);
    final cd = math.cos(dir), sd = math.sin(dir);
    for (final f in _particles.school) {
      final wig = math.sin(t * 9 + f.ph) * 3;
      final lx = f.dx + math.sin(t * 3.1 + f.ph) * 4, ly = f.dy + wig;
      final pos = head + Offset(lx * cd - ly * sd, lx * sd + ly * cd);
      // Each fish flashes as it turns its side to the sun.
      final flash = .5 + .5 * math.sin(t * 14 + f.ph * 3);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(dir + math.cos(t * 9 + f.ph) * .25);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: f.len, height: f.len * .34),
        Paint()..color = Color.lerp(OpeningColors.fishBody, OpeningColors.grainShine, flash)!.withValues(alpha: a * (.75 + .25 * flash)),
      );
      if (flash > .75) {
        canvas.drawCircle(Offset.zero, 4, Paint()..color = _gold(a * (flash - .75) * 2.4));
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_FilmPainter old) => old.t != t;
}

// ---------------------------------------------------------------------------
// Rice for the Tinagba harvest and a coconut palm, drawn in code so they
// grow, unfold and bend.

typedef _P = Offset;

_P _q(_P a, _P c, _P b, double u) =>
    Offset((1 - u) * (1 - u) * a.dx + 2 * (1 - u) * u * c.dx + u * u * b.dx, (1 - u) * (1 - u) * a.dy + 2 * (1 - u) * u * c.dy + u * u * b.dy);

_P _qt(_P a, _P c, _P b, double u) {
  final x = 2 * (1 - u) * (c.dx - a.dx) + 2 * u * (b.dx - c.dx);
  final y = 2 * (1 - u) * (c.dy - a.dy) + 2 * u * (b.dy - c.dy);
  final l = math.sqrt(x * x + y * y);
  return l == 0 ? const Offset(1, 0) : Offset(x / l, y / l);
}

class _Land {
  _Land(this.t);

  final double t;
  double _bend = 0, _bh = 220;

  /// Bends a point by the wind, more the higher it is.
  _P _bp(_P p) {
    final s = _cl(-p.dy / _bh);
    return Offset(p.dx + _bend * s * s, p.dy);
  }

  void paint(Canvas canvas) {
    if (t < 1.85) return;
    final mq = _gather(t), fade = 1 - _seg(t, 3.15, 3.5);
    if (fade <= 0) return;
    final push = 20 * math.exp(-math.max(0, t - 2.05) * 2.4) * _seg(t, 1.85, 2.05);
    final breeze = math.sin(t * 2.1) * 4 * _seg(t, 2.1, 2.6);

    canvas.save();
    // Into the seal's green field, below its mountain.
    canvas.translate(_lerp(24, 150, mq), _lerp(690, 374, mq));
    canvas.rotate(_lerp(0, .12, mq));
    canvas.scale(_lerp(1, .2, mq));
    _bend = push + breeze;
    _withAlpha(canvas, _seg(t, 1.85, 1.95) * fade, _rice);
    canvas.restore();

    // Onto the seal's own coconut palms, right of its obelisk.
    final sc = _lerp(1, .2, mq);
    canvas.save();
    canvas.translate(_lerp(350, 214, mq), _lerp(700, 378, mq));
    canvas.rotate(_lerp(-.18, 0, _oC(_seg(t, 1.95, 2.6))));
    canvas.scale(sc);
    _bend = -(push * .7 + breeze * 1.3);
    _palm(canvas, _seg(t, 1.95, 2.05) * fade);
    canvas.restore();
  }

  void _withAlpha(Canvas canvas, double alpha, void Function(Canvas) draw) {
    if (alpha <= 0) return;
    if (alpha >= 1) return draw(canvas);
    canvas.saveLayer(null, Paint()..color = AppColors.surface.withValues(alpha: alpha));
    draw(canvas);
    canvas.restore();
  }

  /// A leaf blade: a tapered ribbon along a curve, with a light edge.
  void _blade(Canvas canvas, _P a, _P c, _P b, double w, double grow, Paint fill, Color edge) {
    if (grow <= 0) return;
    const n = 16;
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final u = i / n * grow, p = _q(a, c, b, u), tn = _qt(a, c, b, u);
      final ww = w * math.pow(math.sin(math.pi * math.min(.98, u * .92 + .04)), .7) * (u < grow - .02 ? 1 : .3);
      left.add(_bp(Offset(p.dx - tn.dy * ww, p.dy + tn.dx * ww)));
      right.add(_bp(Offset(p.dx + tn.dy * ww, p.dy - tn.dx * ww)));
    }
    final shape = Path()..addPolygon([...left, ...right.reversed], true);
    canvas.drawPath(shape, fill);
    canvas.drawPath(
      Path()..addPolygon(left, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7
        ..color = edge,
    );
  }

  void _curve(Canvas canvas, _P a, _P c, _P b, double grow, double width, Paint paint) {
    if (grow <= 0) return;
    final points = [for (var i = 0; i <= 18; i++) _bp(_q(a, c, b, i / 18 * grow))];
    canvas.drawPath(
      Path()..addPolygon(points, false),
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static const _riceLeaves = [
    (Offset(0, 0), Offset(-10, -70), Offset(-44, -128), 6.5),
    (Offset(2, 0), Offset(20, -58), Offset(70, -92), 5.5),
    (Offset(0, 0), Offset(-4, -105), Offset(-24, -172), 5.0),
    (Offset(4, 0), Offset(44, -36), Offset(104, -54), 4.5),
    (Offset(0, 0), Offset(8, -80), Offset(14, -148), 4.5),
  ];

  static const _riceStems = [
    (a: Offset(3, 0), c: Offset(8, -120), b: Offset(26, -204), dc: Offset(96, -238), de: Offset(150, -118), ph: 0.0),
    (a: Offset(5, 0), c: Offset(16, -104), b: Offset(44, -178), dc: Offset(112, -196), de: Offset(168, -78), ph: 1.3),
    (a: Offset(1, 0), c: Offset(-2, -112), b: Offset(4, -192), dc: Offset(62, -228), de: Offset(98, -132), ph: 2.4),
  ];

  void _rice(Canvas canvas) {
    _bh = 230;
    final gs = _oC(_seg(t, 1.85, 2.45)), gl = _oC(_seg(t, 1.85, 2.4)), gp = _seg(t, 2.15, 2.8);
    final leaf = Paint()
      ..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(0, -170), const [
        OpeningColors.riceLeafDark,
        OpeningColors.green,
        OpeningColors.riceLeafLight,
      ], const [0, .55, 1]);
    for (var i = 0; i < _riceLeaves.length; i++) {
      final l = _riceLeaves[i];
      _blade(canvas, l.$1, l.$2, l.$3, l.$4, _cl(gl * 1.15 - i * .06), leaf, OpeningColors.riceLeafEdge.withValues(alpha: .35));
    }
    final stem = ui.Gradient.linear(const Offset(0, 0), const Offset(0, -210), const [
      OpeningColors.riceStemBase,
      OpeningColors.riceStemMid,
      OpeningColors.riceHead,
    ], const [0, .7, 1]);
    for (final s in _riceStems) {
      _curve(canvas, s.a, s.c, s.b, gs, 2.2, Paint()..shader = stem);
      if (gs < 1) continue;
      final sway = math.sin(t * 2.4 + s.ph) * 3 * _seg(t, 2.2, 2.7);
      final de = Offset(s.de.dx + sway, s.de.dy + sway.abs() * .4);
      final pg = _oC(_cl(gp * 1.4 - s.ph * .08));
      _curve(canvas, s.b, s.dc, de, pg, 1.3, Paint()..color = OpeningColors.riceHead.withValues(alpha: .95));
      // Grains appear one by one along the drooping head.
      const ng = 13;
      for (var i = 0; i < ng; i++) {
        final u = .1 + i / ng * .9;
        final pop = _oC(_cl((pg - u) / .12 + .2));
        if (pop <= 0) continue;
        final p = _bp(_q(s.b, s.dc, de, u)), tn = _qt(s.b, s.dc, de, u);
        for (final side in const [-1.0, 1.0]) {
          final ang = math.atan2(tn.dy, tn.dx) + side * .75;
          final off = 4.6 * side;
          final sc = pop * (1 - u * .25);
          canvas.save();
          canvas.translate(p.dx - tn.dy * off, p.dy + tn.dx * off);
          canvas.rotate(ang);
          canvas.scale(sc);
          canvas.drawOval(Rect.fromCenter(center: const Offset(3, 0), width: 3.2, height: 1.8), Paint()..color = OpeningColors.grainHusk);
          canvas.drawOval(Rect.fromCenter(center: const Offset(8, 0), width: 11.6, height: 5.2), Paint()..color = OpeningColors.gold);
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(7, -.9), width: 6, height: 1.8),
            Paint()..color = OpeningColors.grainShine.withValues(alpha: .9),
          );
          canvas.restore();
        }
      }
    }
  }

  void _frond(Canvas canvas, List<_P> rach, double gr, double gu, bool dark, double scale) {
    final a = rach[0], c = rach[1], b = rach[2];
    _curve(canvas, a, c, b, gr, 2.4 * scale, Paint()..color = dark ? OpeningColors.palmRachisShade : OpeningColors.palmRachisLight);
    const n = 17;
    for (var i = 0; i < n; i++) {
      final k = .1 + i / n * .88;
      if (k > gr) break;
      final open = _oC(_cl((gu - k * .55) / .45));
      final p = _q(a, c, b, k), tn = _qt(a, c, b, k);
      final len = (26 + 64 * math.sin(math.pi * (.15 + .75 * k))) * (1 - .25 * k) * scale, w = (5.2 - 2 * k) * scale;
      for (final side in const [-1.0, 1.0]) {
        final ang = side * _lerp(.06, 1.0 - .3 * k, open);
        final ca = math.cos(ang), sa = math.sin(ang);
        final dx = tn.dx * ca - tn.dy * sa, dy = tn.dx * sa + tn.dy * ca;
        final tip = Offset(p.dx + dx * len, p.dy + dy * len + len * .22 * open);
        final mid = Offset(p.dx + dx * len * .55, p.dy + dy * len * .55 - len * .06);
        final fill = dark
            ? (side > 0 ? OpeningColors.palmLeafShadeA : OpeningColors.palmLeafShadeB)
            : (side > 0 ? OpeningColors.palmLeafLight : OpeningColors.green);
        _blade(
          canvas,
          p,
          mid,
          tip,
          w,
          open > 0 ? 1 : 0,
          Paint()..color = fill,
          dark ? OpeningColors.palmEdgeShade.withValues(alpha: .15) : OpeningColors.palmEdgeLight.withValues(alpha: .42),
        );
      }
    }
  }

  void _palm(Canvas canvas, double alpha) {
    _bh = 210;
    final gr = _oC(_seg(t, 1.95, 2.45)), gu = _seg(t, 2.05, 2.85);
    _withAlpha(canvas, alpha * .85, (c) => _frond(c, const [Offset(0, 0), Offset(-8, -120), Offset(-58, -205)], gr, gu, true, .85));
    _withAlpha(canvas, alpha, (c) => _frond(c, const [Offset(0, 0), Offset(-34, -146), Offset(-168, -182)], gr, gu, false, 1));
  }
}

// ---------------------------------------------------------------------------
// Over the seal: its sweep of light and ripple rings, and the gold flare.

class _LightPainter extends CustomPainter {
  _LightPainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final seal = _SealGeom.at(t);
    final k = _zoom(t);
    canvas.save();
    canvas.translate(_cx, _cy);
    canvas.scale(k);
    canvas.translate(-_cx, -_cy);
    final centre = Offset(_cx, seal.y);
    final r = seal.r;

    final sw = _seg(t, 3.6, 4.15);
    if (sw > 0 && sw < 1) {
      canvas.save();
      canvas.clipPath(Path()..addOval(Rect.fromCircle(center: centre, radius: r)));
      final bx = _lerp(-1.4, 1.4, _ioC(sw)) * r;
      canvas.drawRect(
        Rect.fromCircle(center: centre, radius: r),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            Offset(_cx + bx - 40, seal.y - 20),
            Offset(_cx + bx + 40, seal.y + 20),
            [_cloud(0), _cloud(.5), _cloud(0)],
            const [0, .5, 1],
          ),
      );
      canvas.restore();
    }

    for (final (start, blue) in const [(3.0, false), (3.16, true), (4.05, false)]) {
      final p = _seg(t, start, start + 1.0);
      if (p <= 0 || p >= 1) continue;
      final late = start > 4;
      final color = blue ? OpeningColors.blue : OpeningColors.cloud;
      canvas.drawCircle(
        centre,
        r * (late ? 1 : seal.rr) + 70 * _oC(p),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - p) + .5
          ..color = color.withValues(alpha: (1 - p) * (late ? .3 : .5)),
      );
    }
    canvas.restore();

    final p = _seg(t, 3.75, 4.35);
    if (p > 0 && p < 1) {
      final a = math.sin(math.pi * p);
      canvas.save();
      canvas.translate(_cx, 481);
      canvas.scale(_oC(p) * 180, 7);
      canvas.drawCircle(
        Offset.zero,
        1,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, 1, [
            OpeningColors.flareCore.withValues(alpha: .95 * a),
            OpeningColors.gold.withValues(alpha: .85 * a),
            OpeningColors.gold.withValues(alpha: .22 * a),
            OpeningColors.gold.withValues(alpha: 0),
          ], const [0, .15, .5, 1]),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.t != t;
}

/// The seal opens as a ripple: a wavering circle growing to its full size.
class _RippleClipper extends CustomClipper<Path> {
  _RippleClipper(this.rr, this.t);

  final double rr, t;

  @override
  Path getClip(Size size) {
    if (rr >= 1) return Path()..addRect((Offset.zero & size).inflate(size.width));
    final c = size.center(Offset.zero), r = size.width / 2;
    final path = Path();
    for (var a = 0; a <= 72; a++) {
      final th = a / 72 * math.pi * 2;
      final rad = r * 1.02 * rr * (1 + .05 * (1 - rr) * math.sin(th * 7 + t * 9));
      final p = c + Offset(math.cos(th), math.sin(th)) * rad;
      a == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  bool shouldReclip(_RippleClipper old) => old.rr != rr || old.t != t;
}
