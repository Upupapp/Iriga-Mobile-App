import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../utils/iriga_map.dart';
import 'opening_stage.dart';

/// The opening film, played by [SplashScreen] before the welcome pages:
/// "Iriga, extruded" (owner's pick, 2026-12-04, proposal F).
///
/// Iriga's real outline becomes a 3D model on the app's navy, drawn in the
/// palette only, for a 360 x 760 phone and scaled to cover any screen:
///
/// * 0 - 1.4 s: seen from above, the city boundary draws itself in gold, then
///   lifts into a slab as the camera tilts.
/// * 1.0 - 2.1 s: Mount Iriga rises in seven stacked contour layers, navy at
///   the foot to sky tint at the top, its crater left open.
/// * 1.65 - 3.15 s: the 36 barangays rise as columns of gold light, the town
///   centre first, then arc in to the town centre.
/// * 3.05 - 4.3 s: the camera rises, the model gathers in and fades, and the
///   seal turns in like a coin on its gold ring as the edges darken.
/// * 4.15 - 5.0 s: the name and the city's motto rise.
///
/// The model is projected and shaded here, each frame, from [IrigaMap]. The
/// last frame is the welcome pages' first (see [OpeningStage]), so the
/// hand-off between the two screens does not show.
class OpeningFilm extends StatelessWidget {
  const OpeningFilm({super.key, required this.time});

  /// Seconds into the film. Past [end] it holds its last frame.
  final double time;

  /// The film's length: the name and motto are fully in.
  static const end = 5.0;

  /// The name, and the city's motto from its seal.
  static const title = 'LUNGSOD NG IRIGA';
  static const tagline = 'I-RAGA SA SUMAGANG';

  /// Nothing to load: every piece is drawn in code. Kept so the splash can
  /// ask, should the film ever take artwork again.
  static Future<void> preload() async {}

  @override
  Widget build(BuildContext context) {
    final t = time;
    final sp = seg(t, 3.6, 4.3);
    return StageCover(
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          CustomPaint(painter: OpeningBackdropPainter(vignette: easeInOutCubic(seg(t, 3.6, 4.3)))),
          CustomPaint(painter: _CityPainter(t)),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Opacity(
                opacity: math.min(1, sp * 3),
                alwaysIncludeSemantics: true,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    OpeningSeal(
                      centre: OpeningStage.sealCentre,
                      radius: OpeningStage.sealRadius,
                      turn: (1 - easeOutBack(sp)) * 1.5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          OpeningNameplate(
            name: OpeningFilm.title,
            motto: OpeningFilm.tagline,
            title: easeOutCubic(seg(t, 4.15, 4.7)),
            mottoIn: easeOutCubic(seg(t, 4.3, 4.85)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// The model: the boundary as a slab, Mount Iriga as contour layers, and the
// barangays as points on top, in a world where 1 unit is 300 tracing pixels.

class _V3 {
  const _V3(this.x, this.y, this.z);
  final double x, y, z;
  _V3 operator -(_V3 o) => _V3(x - o.x, y - o.y, z - o.z);
  _V3 operator *(double s) => _V3(x * s, y * s, z * s);
  double dot(_V3 o) => x * o.x + y * o.y + z * o.z;
}

/// A point on the ground: (east, south).
typedef _G = ({double x, double z});

_G _world(Offset p) => (x: (p.dx - IrigaMap.centre.dx) / 300, z: (p.dy - IrigaMap.centre.dy) / 300);

final class _Model {
  _Model._(this.boundary, this.orient, this.rings, this.hub, this.barangays, this.distance);

  final List<_G> boundary;

  /// +1 or -1: which way the boundary winds, so walls know their outside.
  final double orient;

  /// Mount Iriga's seven contour layers, outermost first.
  final List<List<_G>> rings;
  final _G hub;
  final List<_G> barangays;

  /// Each barangay's distance from the town centre, 0 to 1.
  final List<double> distance;

  static final instance = () {
    final boundary = [for (final p in IrigaMap.boundary) _world(p)];
    var area = 0.0;
    for (var i = 0; i < boundary.length; i++) {
      final a = boundary[i], b = boundary[(i + 1) % boundary.length];
      area += a.x * b.z - b.x * a.z;
    }
    final m = _world(IrigaMap.mountain);
    final rings = <List<_G>>[];
    for (var k = 7; k >= 1; k--) {
      final rx = (6 + 8.5 * k) / .52 / 300 * .82, ry = (8 + 10.5 * k) / .52 / 300 * .82;
      rings.add([
        for (var i = 0; i < 48; i++)
          () {
            final a = i / 48 * 2 * math.pi;
            final w = 1 + .05 * math.sin(a * 3 + k) + .03 * math.sin(a * 7 - k * 2);
            return (x: m.x + math.cos(a) * rx * w, z: m.z + math.sin(a) * ry * w * (1 + .06 * math.cos(a)));
          }(),
      ]);
    }
    final hub = _world(IrigaMap.hub);
    final barangays = [for (final p in IrigaMap.barangays) _world(p)];
    final d = [for (final b in barangays) math.sqrt(math.pow(b.x - hub.x, 2) + math.pow(b.z - hub.z, 2))];
    final most = d.reduce(math.max);
    return _Model._(boundary, area.sign, rings, hub, barangays, [for (final v in d) v / most]);
  }();
}

bool _inside(_G p, List<_G> poly) {
  var c = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final a = poly[i], b = poly[j];
    if ((a.z > p.z) != (b.z > p.z) && p.x < (b.x - a.x) * (p.z - a.z) / (b.z - a.z) + a.x) c = !c;
  }
  return c;
}

/// The camera at time t: where it is, and its forward, right and up axes.
class _Camera {
  _Camera(double t) {
    final yaw = lerpD(0, -.55, easeInOutCubic(seg(t, .5, 3.3)));
    var pitch = lerpD(1.45, .72, easeInOutCubic(seg(t, .7, 1.9)));
    pitch = lerpD(pitch, 1.5, easeInOutCubic(seg(t, 3.05, 3.8)));
    var d = lerpD(3.8, 3.3, easeInOutCubic(seg(t, .6, 2.2)));
    d = lerpD(d, 4.6, easeInOutCubic(seg(t, 3.05, 3.8)));
    const target = _V3(0, .08, .08);
    eye = _V3(
      target.x + d * math.cos(pitch) * math.sin(yaw),
      target.y + d * math.sin(pitch),
      target.z + d * math.cos(pitch) * math.cos(yaw),
    );
    final f = target - eye;
    final fl = math.sqrt(f.dot(f));
    forward = f * (1 / fl);
    final h = math.sqrt(forward.x * forward.x + forward.z * forward.z);
    right = _V3(-forward.z / h, 0, forward.x / h);
    up = _V3(
      right.y * forward.z - right.z * forward.y,
      right.z * forward.x - right.x * forward.z,
      right.x * forward.y - right.y * forward.x,
    );
  }

  late final _V3 eye, forward, right, up;
  static const focal = 540.0, centreY = 380.0;

  /// The stage point for a world point, or null behind the camera.
  Offset? project(_V3 p) {
    final v = p - eye;
    final z = v.dot(forward);
    if (z < .05) return null;
    return Offset(180 + focal * v.dot(right) / z, centreY - focal * v.dot(up) / z);
  }
}

class _CityPainter extends CustomPainter {
  _CityPainter(this.t);

  final double t;

  static const _light = _V3(-.45 / 1.0124, .75 / 1.0124, .5 / 1.0124);
  static const _layers = [
    AppColors.navy700,
    AppColors.brand700,
    AppColors.brand600,
    AppColors.brand500,
    AppColors.brand300,
    AppColors.brand200,
    AppColors.brand100,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fade = 1 - seg(t, 3.35, 3.7);
    if (fade <= 0) return;
    final cam = _Camera(t);
    final m = _Model.instance;
    final shrink = 1 - .6 * easeInOutCubic(seg(t, 3.1, 3.7));
    Offset? p3(double x, double y, double z) => cam.project(_V3(x * shrink, y * shrink, z * shrink));

    canvas.saveLayer(Offset.zero & size, Paint()..color = AppColors.navy950.withValues(alpha: fade));

    // A faint floor grid.
    for (var i = -10; i <= 10; i++) {
      for (final across in [false, true]) {
        final v = i * .22;
        final path = Path();
        var ok = true;
        for (var j = -10; j <= 10; j++) {
          final u = j * .22;
          final p = across ? p3(v, 0, u) : p3(u, 0, v);
          if (p == null) {
            ok = false;
            break;
          }
          j == -10 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        if (!ok) continue;
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .6
            ..color = AppColors.brand300.withValues(alpha: .16 * (1 - i.abs() / 11)),
        );
      }
    }

    final slab = .07 * easeInOutCubic(seg(t, .75, 1.35));

    // Its soft shadow, then the city slab.
    if (slab > 0) {
      final shadow = _poly([for (final g in m.boundary) p3(g.x + .04, 0, g.z + .05)]);
      if (shadow != null) {
        canvas.drawPath(
          shadow,
          Paint()
            ..color = AppColors.navy950.withValues(alpha: .6 * slab / .07)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }
      _prism(
        canvas,
        cam,
        p3,
        m.boundary,
        0,
        slab,
        m.orient,
        Paint()..shader = ui.Gradient.linear(const Offset(0, 150), const Offset(0, 640), const [AppColors.navy700, AppColors.navy800]),
        AppColors.brand700,
        shrink,
      );
    }

    // The boundary, drawn in gold, riding the slab's top edge.
    final drawn = easeOutCubic(seg(t, 0, .95));
    final edge = [for (final g in m.boundary) p3(g.x, slab, g.z)];
    if (edge.every((p) => p != null)) {
      final n = edge.length;
      final upTo = drawn * n;
      final path = Path()..moveTo(edge[0]!.dx, edge[0]!.dy);
      for (var i = 1; i <= upTo.floor() && i <= n; i++) {
        final p = edge[i % n]!;
        path.lineTo(p.dx, p.dy);
      }
      if (upTo < n) {
        final a = edge[upTo.floor() % n]!, b = edge[(upTo.floor() + 1) % n]!;
        final u = upTo - upTo.floor();
        path.lineTo(lerpD(a.dx, b.dx, u), lerpD(a.dy, b.dy, u));
      } else {
        path.close();
      }
      final gold = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.gold500;
      canvas.drawPath(path, Paint.from(gold)
        ..strokeWidth = 4
        ..color = AppColors.gold500.withValues(alpha: .5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawPath(path, gold);
    }

    // Mount Iriga, rising as stacked contour layers.
    final heights = <double>[];
    var y = slab;
    for (var i = 0; i < m.rings.length; i++) {
      final u = easeOutCubic(seg(t, 1.0 + i * .12, 1.5 + i * .12));
      final top = y + .045 * u;
      heights.add(top);
      if (u > 0) {
        _prism(
          canvas,
          cam,
          p3,
          m.rings[i],
          y,
          top,
          1,
          Paint()..color = _layers[i],
          _layers[i],
          shrink,
          rim: AppColors.surface.withValues(alpha: .18 + i * .05),
        );
      }
      y = top;
    }

    // The breached crater.
    final crater = seg(t, 1.85, 2.1);
    if (crater > 0) {
      final mc = _world(IrigaMap.mountain);
      final path = _poly([
        for (var i = 0; i < 24; i++) p3(mc.x + .035 + math.cos(i / 24 * 2 * math.pi) * .045, y + .0005, mc.z - .01 + math.sin(i / 24 * 2 * math.pi) * .03),
      ]);
      if (path != null) canvas.drawPath(path, Paint()..color = AppColors.navy800.withValues(alpha: crater));
    }

    double heightAt(_G g) {
      var h = slab;
      for (var i = 0; i < m.rings.length; i++) {
        if (_inside(g, m.rings[i])) h = heights[i];
      }
      return h;
    }

    // The 36 barangays rise as light, then link to the town centre.
    final hubH = heightAt(m.hub);
    final hub = p3(m.hub.x, hubH, m.hub.z);
    final columns = <({Offset base, Offset top, double rise, double h, _G g, double d})>[];
    for (var i = 0; i < m.barangays.length; i++) {
      final g = m.barangays[i], d = m.distance[i];
      final h = heightAt(g);
      final rise = easeOutCubic(seg(t, 1.65 + d * .8, 2.15 + d * .8));
      final base = p3(g.x, h, g.z), top = p3(g.x, h + .2 * rise, g.z);
      if (base != null && top != null) columns.add((base: base, top: top, rise: rise, h: h, g: g, d: d));
    }
    columns.sort((a, b) => a.base.dy.compareTo(b.base.dy));

    final link = easeInOutCubic(seg(t, 2.45, 3.15));
    if (link > 0 && hub != null) {
      final arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..color = AppColors.gold300.withValues(alpha: .55);
      for (final c in columns) {
        final path = Path();
        var ok = true;
        for (var i = 0; i <= 20; i++) {
          final u = i / 20 * link;
          final p = p3(
            lerpD(c.g.x, m.hub.x, u),
            lerpD(c.h + .2 * c.rise, hubH + .2, u) + math.sin(math.pi * u) * .12 * (c.d + .3),
            lerpD(c.g.z, m.hub.z, u),
          );
          if (p == null) {
            ok = false;
            break;
          }
          i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
        }
        if (ok) canvas.drawPath(path, arc);
      }
    }

    for (final c in columns) {
      if (c.rise <= 0) continue;
      canvas.drawLine(
        c.base,
        c.top,
        Paint()
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(c.base, c.top, [AppColors.gold500.withValues(alpha: .95), AppColors.gold200.withValues(alpha: 0)]),
      );
      canvas.drawCircle(
        c.base,
        4,
        Paint()
          ..color = AppColors.gold500.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(c.base, 2.6, Paint()..color = AppColors.gold500);
      canvas.drawCircle(c.top, 1.6 * c.rise, Paint()..color = AppColors.surface);
    }

    if (hub != null && link > 0) {
      final pulse = (t * 1.4) % 1;
      canvas.drawCircle(
        hub,
        4 + pulse * 22,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.gold500.withValues(alpha: (1 - pulse) * .8),
      );
      canvas.drawCircle(hub, 5, Paint()..color = AppColors.surface);
    }

    canvas.restore();
  }

  /// A closed path through stage points, or null if any is behind the camera.
  static Path? _poly(List<Offset?> points) {
    if (points.any((p) => p == null)) return null;
    final path = Path()..moveTo(points[0]!.dx, points[0]!.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p!.dx, p.dy);
    }
    return path..close();
  }

  /// A flat shape lifted from [y0] to [y1]: its walls that face the camera,
  /// shaded by the light and drawn far to near, then its top.
  void _prism(
    Canvas canvas,
    _Camera cam,
    Offset? Function(double, double, double) p3,
    List<_G> poly,
    double y0,
    double y1,
    double orient,
    Paint top,
    Color wall,
    double shrink, {
    Color? rim,
  }) {
    final low = [for (final g in poly) p3(g.x, y0, g.z)];
    final high = [for (final g in poly) p3(g.x, y1, g.z)];
    if (low.any((p) => p == null) || high.any((p) => p == null)) return;
    if (y1 - y0 > .001) {
      final walls = <({double far, Path path, Color colour})>[];
      for (var i = 0; i < poly.length; i++) {
        final j = (i + 1) % poly.length;
        final a = poly[i], b = poly[j];
        var nx = (b.z - a.z) * orient, nz = -(b.x - a.x) * orient;
        final nl = math.sqrt(nx * nx + nz * nz);
        if (nl == 0) continue;
        nx /= nl;
        nz /= nl;
        final mid = _V3((a.x + b.x) / 2 * shrink, (y0 + y1) / 2 * shrink, (a.z + b.z) / 2 * shrink);
        if (nx * (cam.eye.x - mid.x) + nz * (cam.eye.z - mid.z) <= 0) continue;
        final k = .55 + .55 * math.max(0, nx * _light.x + nz * _light.z);
        final to = cam.eye - mid;
        walls.add((
          far: to.dot(to),
          path: Path()
            ..moveTo(low[i]!.dx, low[i]!.dy)
            ..lineTo(low[j]!.dx, low[j]!.dy)
            ..lineTo(high[j]!.dx, high[j]!.dy)
            ..lineTo(high[i]!.dx, high[i]!.dy)
            ..close(),
          colour: Color.from(alpha: 1, red: math.min(1, wall.r * k), green: math.min(1, wall.g * k), blue: math.min(1, wall.b * k)),
        ));
      }
      walls.sort((a, b) => b.far.compareTo(a.far));
      for (final w in walls) {
        canvas.drawPath(w.path, Paint()..color = w.colour);
        canvas.drawPath(
          w.path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = .5
            ..color = w.colour,
        );
      }
    }
    final face = _poly(high)!;
    canvas.drawPath(face, top);
    if (rim != null) {
      canvas.drawPath(
        face,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .7
          ..color = rim,
      );
    }
  }

  @override
  bool shouldRepaint(_CityPainter old) => old.t != t;
}
