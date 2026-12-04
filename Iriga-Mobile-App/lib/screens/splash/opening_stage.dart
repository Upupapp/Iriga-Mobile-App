import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';
import '../../widgets/seal_badge.dart';

/// What the opening film and the welcome pages share, so that the film's last
/// frame and the welcome pages' first frame are the same picture and the
/// hand-off between the two screens cannot be seen.
///
/// Both draw on a 360 x 760 stage scaled to cover the screen: the navy
/// backdrop, the vignette, the seal on its gold ring at [sealCentre], and the
/// name and motto under it.
abstract final class OpeningStage {
  static const size = Size(360, 760);

  /// The seal's centre and radius on the stage, as the film leaves it.
  static const sealCentre = Offset(180, 300);
  static const sealRadius = 94.0;

  /// The gold ring around the seal sits this far outside it.
  static const ringGap = 10.0;

  /// The top of the name, and of the motto under it.
  static const titleTop = 414.0;
  static const mottoTop = 461.0;

  /// The scale that makes the stage cover [screen].
  static double scaleFor(Size screen) => math.max(screen.width / size.width, screen.height / size.height);

  /// Where the stage's top-left corner lands on [screen].
  static Offset originFor(Size screen) {
    final s = scaleFor(screen);
    return Offset((screen.width - size.width * s) / 2, (screen.height - size.height * s) / 2);
  }

  /// A stage point, on [screen].
  static Offset toScreen(Size screen, Offset p) => originFor(screen) + p * scaleFor(screen);
}

// The film's clock: a share of a span, and the easings the prototype used.
double clamp01(double x) => x.clamp(0.0, 1.0);
double seg(double t, double a, double b) => clamp01((t - a) / (b - a));
double lerpD(double a, double b, double p) => a + (b - a) * p;
double easeOutCubic(double p) => 1 - math.pow(1 - p, 3).toDouble();
double easeInOutCubic(double p) => p < .5 ? 4 * p * p * p : 1 - math.pow(-2 * p + 2, 3) / 2;

/// Out with a little overshoot: the seal settling as it turns to face us.
double easeOutBack(double p) {
  if (p <= 0) return 0;
  if (p >= 1) return 1;
  const c1 = 1.70158, c3 = c1 + 1;
  return 1 + c3 * math.pow(p - 1, 3) + c1 * math.pow(p - 1, 2);
}

/// Lays [child] out on the 360 x 760 stage, scaled to cover the box it is
/// given and centred, as the film is.
class StageCover extends StatelessWidget {
  const StageCover({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final screen = box.biggest;
        final s = OpeningStage.scaleFor(screen);
        final o = OpeningStage.originFor(screen);
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: o.dx,
                top: o.dy,
                width: OpeningStage.size.width * s,
                height: OpeningStage.size.height * s,
                child: FittedBox(
                  fit: BoxFit.fill,
                  child: SizedBox.fromSize(size: OpeningStage.size, child: child),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The navy behind everything: Iriga Navy lifting to navy 800 behind the seal.
class OpeningBackdropPainter extends CustomPainter {
  const OpeningBackdropPainter({this.vignette = 0});

  /// 0 to 1: the soft darkening at the edges as the seal arrives.
  final double vignette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width / 2, size.height * .45),
          size.height * .74,
          const [AppColors.navy800, AppColors.navy950],
        ),
    );
    if (vignette > 0) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset(size.width / 2, size.height * .42),
            size.height * .56,
            [
              AppColors.navy950.withValues(alpha: 0),
              AppColors.navy950.withValues(alpha: .45 * vignette),
              AppColors.navy950.withValues(alpha: .85 * vignette),
            ],
            const [.55, .85, 1],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(OpeningBackdropPainter old) => old.vignette != vignette;
}

/// The seal as a coin on its gold ring, turned [turn] radians away from us
/// (0 faces us). Drawn [radius] across from [centre] on the stage.
class OpeningSeal extends StatelessWidget {
  const OpeningSeal({super.key, required this.centre, required this.radius, this.turn = 0, this.ring = 1, this.shadow = 0});

  final Offset centre;
  final double radius;
  final double turn;

  /// 0 to 1: the gold ring's strength.
  final double ring;

  /// 0 to 1: the seal's soft drop shadow.
  final double shadow;

  @override
  Widget build(BuildContext context) {
    final cs = math.cos(turn).abs();
    final outer = radius + OpeningStage.ringGap * ring;
    return Positioned(
      left: centre.dx - outer - 12,
      top: centre.dy - outer,
      width: outer * 2 + 24,
      height: outer * 2,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (ring > 0) CustomPaint(size: Size(outer * 2 + 24, outer * 2), painter: _CoinPainter(turn: turn, radius: radius, ring: ring)),
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(math.max(.001, cs), 1, 1),
            child: SizedBox.square(
              dimension: radius * 2,
              child: SealBadge(shadow: shadow, semanticLabel: 'Official seal of the City of Iriga'),
            ),
          ),
        ],
      ),
    );
  }
}

/// The coin's gold edge (seen while it turns), its navy face and gold ring.
class _CoinPainter extends CustomPainter {
  const _CoinPainter({required this.turn, required this.radius, required this.ring});

  final double turn;
  final double radius;
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = radius + OpeningStage.ringGap * ring;
    final cs = math.cos(turn).abs();
    final edge = 10 * math.sin(turn);
    final o = ring.clamp(0.0, 1.0);
    if (edge.abs() > .01) {
      canvas.drawOval(
        Rect.fromCenter(center: c + Offset(edge / 2, 0), width: 2 * (r * cs) + edge.abs(), height: 2 * r),
        Paint()..color = AppColors.gold300.withValues(alpha: o),
      );
    }
    final face = Rect.fromCenter(center: c, width: 2 * r * cs, height: 2 * r);
    canvas.drawOval(face, Paint()..color = AppColors.navy900.withValues(alpha: o));
    canvas.drawOval(
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.gold500.withValues(alpha: o),
    );
  }

  @override
  bool shouldRepaint(_CoinPainter old) => old.turn != turn || old.radius != radius || old.ring != ring;
}

/// "LUNGSOD NG IRIGA" and the motto between two gold rules, on the stage.
///
/// [title] and [motto] (0 to 1) bring each in, rising; [leave] (0 to 1) takes
/// both away again, dropping, as the welcome pages begin.
class OpeningNameplate extends StatelessWidget {
  const OpeningNameplate({super.key, required this.name, required this.motto, required this.title, required this.mottoIn, this.leave = 0});

  final String name;
  final String motto;
  final double title;
  final double mottoIn;
  final double leave;

  @override
  Widget build(BuildContext context) {
    final drop = 10 * leave;
    final keep = 1 - leave;
    return Stack(
      children: [
        Positioned(
          left: 15,
          width: OpeningStage.size.width - 30,
          top: OpeningStage.titleTop + 14 * (1 - title) + drop,
          child: Opacity(
            opacity: clamp01(title * keep),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(name, textAlign: TextAlign.center, style: AppTypography.openingTitle.copyWith(color: AppColors.surface)),
            ),
          ),
        ),
        Positioned(
          left: 0,
          width: OpeningStage.size.width,
          top: OpeningStage.mottoTop + 12 * (1 - mottoIn) + drop,
          child: Opacity(
            opacity: clamp01(mottoIn * keep),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Rule(grow: mottoIn, from: Alignment.centerRight),
                const SizedBox(width: 10),
                // Shrinks rather than overflows at a large text size.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(motto, style: AppTypography.openingTagline.copyWith(color: AppColors.gold500, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 10),
                _Rule(grow: mottoIn, from: Alignment.centerLeft),
              ],
            ),
          ),
        ),
      ],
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
        child: Container(width: 26, height: 2, color: AppColors.gold500),
      );
}
