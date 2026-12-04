import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_status.dart';
import '../../theme/app_typography.dart';
import '../../utils/iriga_map.dart';
import '../../widgets/seal_badge.dart';
import '../splash/opening_stage.dart';

/// The welcome pages' illustrations (owner's pick, 2026-12-04: "the app in
/// hand"): a real piece of the app floating in 3D over the opening film's
/// navy stage, one per page.
///
/// * Page one: the Digital ID card over Iriga's outline, its 36 barangays
///   lighting up, with Profile, Balita and Services floating around it.
/// * Page two: three request cards; the first turns from Under Verification
///   to Approved.
/// * Page three: an advisory from the City over the Hotlines and Evacuation
///   cards.
///
/// Drawn on a fixed 360 x 320 box scaled to fit the room the page gives it,
/// so its type does not follow the system text size: it is a picture, and the
/// page's semantics describe it once. Every name and number on it is a sample.
abstract final class OnboardingStageGeometry {
  static const box = Size(360, 320);

  /// Page one's ID card: its centre on the box, its scale, and its resting
  /// turn.
  static const cardCentre = Offset(180, 218);
  static const cardScale = .78;
  static const cardRest = -.14;
  static const cardSize = Size(264, 166);

  /// The seal's place on the card, from the card's centre, and its radius.
  static const sealOnCard = Offset(-104, -56);
  static const sealOnCardRadius = 15.0;

  /// The card's transform about its centre for a turn of [turn] radians.
  static Matrix4 cardTransform(double turn) => Matrix4.identity()
    ..setEntry(3, 2, .0012)
    ..rotateY(turn)
    ..scaleByDouble(cardScale, cardScale, 1, 1);

  /// Where the card's seal sits on the box when the card rests.
  static Offset sealOnBox() => cardCentre + MatrixUtils.transformPoint(cardTransform(cardRest), sealOnCard);

  /// The box's scale, and its top-left corner, inside a stage of [stage].
  static double scaleIn(Size stage) => math.min(stage.width / box.width, stage.height / box.height);
  static Offset originIn(Size stage) {
    final k = scaleIn(stage);
    return Offset((stage.width - box.width * k) / 2, (stage.height - box.height * k) / 2);
  }
}

/// One page's picture.
///
/// [since] is seconds since the page arrived, for its own entrance; [time] is
/// the ambient clock (0 under reduce motion and in tests); [floor] (0 to 1)
/// brings in the stage's floor; [cardTurn] is page one's card's turn, and
/// [sealOnCard] whether the seal has landed on it yet.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.page,
    required this.since,
    required this.time,
    this.floor = 1,
    this.cardTurn = OnboardingStageGeometry.cardRest,
    this.sealOnCard = true,
  });

  final int page;
  final double since;
  final double time;
  final double floor;
  final double cardTurn;
  final bool sealOnCard;

  @override
  Widget build(BuildContext context) {
    final bob = 4 * math.sin(time * 1.6);
    return MediaQuery.withNoTextScaling(
      child: FittedBox(
        child: SizedBox.fromSize(
          size: OnboardingStageGeometry.box,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: CustomPaint(painter: _FloorPainter(floor))),
              ...switch (page) {
                0 => _cityPage(bob),
                1 => _requestsPage(bob),
                _ => _alertsPage(bob),
              },
            ],
          ),
        ),
      ),
    );
  }

  double _in(double a, double b) => easeOutCubic(seg(since, a, b));

  List<Widget> _cityPage(double bob) {
    const g = OnboardingStageGeometry.cardCentre;
    const s = OnboardingStageGeometry.cardSize;
    return [
      Positioned.fill(child: CustomPaint(painter: _CityOutlinePainter(since: since, time: time))),
      Positioned(
        left: g.dx - s.width / 2,
        top: g.dy - s.height / 2 + bob,
        width: s.width,
        height: s.height,
        child: Transform(
          key: const Key('onboarding_id_card'),
          alignment: Alignment.center,
          transform: OnboardingStageGeometry.cardTransform(cardTurn),
          child: _IdCard(sealOn: sealOnCard, time: time),
        ),
      ),
      _FloatChip(at: Offset(66, 86 - bob * .6), icon: Icons.person_outline_rounded, label: 'Profile', shown: _in(.5, .9)),
      _FloatChip(at: Offset(298, 46 + bob * .5), icon: Icons.campaign_outlined, label: 'Balita', shown: _in(.62, 1.02)),
      _FloatChip(at: Offset(302, 140 - bob * .4), icon: Icons.account_balance_outlined, label: 'Services', shown: _in(.74, 1.14)),
    ];
  }

  List<Widget> _requestsPage(double bob) {
    // The first request turns from Under Verification to Approved once the
    // page has been up a moment.
    final turned = since > 1.3;
    final rows = [
      ('Barangay Clearance', 'Dokyu · Ref. D-2026-0418', Icons.description_outlined, turned ? AppStatus.approved : AppStatus.underVerification),
      ('Certificate of Residency', 'Dokyu · Ref. D-2026-0391', Icons.description_outlined, AppStatus.released),
      ('Medical Assistance', 'Tulong · Ref. T-2026-0112', Icons.favorite_border_rounded, AppStatus.submitted),
    ];
    return [
      for (var i = 0; i < rows.length; i++)
        () {
          final shown = _in(.1 + i * .12, .55 + i * .12);
          final pop = i == 0 ? math.sin(math.pi * seg(since, 1.3, 1.6)) : 0.0;
          return Positioned(
            left: 36 + 60 * (1 - shown),
            top: 70 + i * 86 - 36 + bob * (1 - i * .3),
            width: 288,
            height: 72,
            child: Opacity(
              opacity: shown,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, .0012)
                  ..rotateY(-.16),
                child: _RequestCard(title: rows[i].$1, reference: rows[i].$2, icon: rows[i].$3, status: rows[i].$4, pop: pop),
              ),
            ),
          );
        }(),
    ];
  }

  List<Widget> _alertsPage(double bob) {
    Widget tilted(Widget child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0012)
            ..rotateY(-.14),
          child: child,
        );
    return [
      Positioned(
        left: 36,
        top: 36 + bob,
        width: 288,
        height: 88,
        child: Opacity(opacity: _in(.1, .55), child: tilted(const _AdvisoryCard())),
      ),
      Positioned(
        left: 38,
        top: 166 + bob * .7,
        width: 140,
        height: 100,
        child: Opacity(opacity: _in(.24, .69), child: tilted(_HotlinesCard(time: time))),
      ),
      Positioned(
        left: 182,
        top: 166 + bob * .7,
        width: 140,
        height: 100,
        child: Opacity(opacity: _in(.38, .83), child: tilted(const _EvacuationCard())),
      ),
    ];
  }
}

// ── Shared type for the picture: fixed sizes, never the system's scale. ────

TextStyle _type(double size, FontWeight weight, Color colour, {double spacing = 0}) =>
    AppTypography.fine.copyWith(fontSize: size, fontWeight: weight, color: colour, letterSpacing: spacing, height: 1.2);

// ── The floor under the cards ──────────────────────────────────────────────

class _FloorPainter extends CustomPainter {
  const _FloorPainter(this.shown);

  final double shown;

  @override
  void paint(Canvas canvas, Size size) {
    if (shown <= 0) return;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(180, 290), width: 340, height: 80),
      Paint()..color = AppColors.brand500.withValues(alpha: .18 * shown),
    );
    final line = Paint()..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      line.color = AppColors.brand300.withValues(alpha: .16 * (1 - i.abs() / 7) * shown);
      canvas.drawLine(Offset(180 + i * 22.0, 250), Offset(180 + i * 70.0, 340), line);
    }
    for (var j = 0; j < 4; j++) {
      final y = 252.0 + j * j * 7 + j * 6;
      line.color = AppColors.brand300.withValues(alpha: .1 * shown);
      canvas.drawLine(Offset(20, y), Offset(340, y), line);
    }
  }

  @override
  bool shouldRepaint(_FloorPainter old) => old.shown != shown;
}

// ── Page one ───────────────────────────────────────────────────────────────

/// Iriga's outline from the opening film, laid back behind the card, with
/// Mount Iriga's contour rings and the 36 barangays lighting up from the
/// town centre outward.
class _CityOutlinePainter extends CustomPainter {
  _CityOutlinePainter({required this.since, required this.time});

  final double since;
  final double time;

  static Offset _place(Offset p) => Offset(180 + (p.dx - 901) * .4, 136 + (p.dy - 598) * .4 * .56);

  static final _outline = () {
    final path = Path();
    for (var i = 0; i < IrigaMap.boundary.length; i++) {
      final p = _place(IrigaMap.boundary[i]);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }();

  static final _barangays = () {
    final hub = _place(IrigaMap.hub);
    final points = [for (final b in IrigaMap.barangays) _place(b)];
    final d = [for (final p in points) (p - hub).distance];
    final most = d.reduce(math.max);
    return [for (var i = 0; i < points.length; i++) (p: points[i], d: d[i] / most)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final shown = easeOutCubic(seg(since, 0, .5));
    if (shown <= 0) return;
    canvas.drawPath(_outline.shift(const Offset(0, 6)), Paint()..color = AppColors.navy950.withValues(alpha: .35 * shown));
    canvas.drawPath(_outline, Paint()..color = AppColors.navy700.withValues(alpha: .55 * shown));
    canvas.drawPath(
      _outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.gold500.withValues(alpha: shown),
    );
    final m = _place(IrigaMap.mountain);
    for (var r = 1; r <= 4; r++) {
      canvas.drawOval(
        Rect.fromCenter(center: m, width: r * 16.0, height: r * 11.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.brand300.withValues(alpha: (.75 - r * .13) * shown),
      );
    }
    for (var i = 0; i < _barangays.length; i++) {
      final b = _barangays[i];
      final rise = easeOutCubic(seg(since, .2 + b.d * .8, .45 + b.d * .8));
      if (rise <= 0) continue;
      final twinkle = .75 + .25 * math.sin(time * 2.2 + i);
      canvas.drawLine(
        b.p,
        b.p - Offset(0, 14 * rise),
        Paint()
          ..strokeWidth = 1.2
          ..color = AppColors.gold300.withValues(alpha: .6 * twinkle),
      );
      canvas.drawCircle(b.p, 2.2, Paint()..color = AppColors.gold500.withValues(alpha: rise * twinkle));
    }
  }

  @override
  bool shouldRepaint(_CityOutlinePainter old) => old.since != since || old.time != time;
}

/// The Digital ID card: a sample resident, verified, with a signed QR code.
class _IdCard extends StatelessWidget {
  const _IdCard({required this.sealOn, required this.time});

  final bool sealOn;
  final double time;

  @override
  Widget build(BuildContext context) {
    final sweep = (time * .35 % 1.6) * 420 - 220;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.brand600, AppColors.navy900]),
          border: Border.all(color: AppColors.surface.withValues(alpha: .25)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            const Positioned(left: 0, right: 0, top: 0, height: 5, child: ColoredBox(color: AppColors.gold500)),
            if (sealOn) const Positioned(left: 13, top: 12, width: 30, height: 30, child: SealBadge()),
            Positioned(left: 50, top: 15, child: Text('LUNGSOD NG IRIGA', style: _type(AppTextSize.fine, FontWeight.w800, AppColors.surface, spacing: .6))),
            Positioned(left: 50, top: 30, child: Text('Digital Resident ID', style: _type(AppTextSize.fine, FontWeight.w400, AppColors.brand100))),
            Positioned(
              left: 14,
              top: 55,
              width: 58,
              height: 70,
              child: DecoratedBox(
                decoration: BoxDecoration(color: AppColors.surface.withValues(alpha: .12), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.person_rounded, size: 56, color: AppColors.brand200),
              ),
            ),
            Positioned(left: 84, top: 58, child: Text('JUAN DELA CRUZ', style: _type(AppTextSize.label, FontWeight.w800, AppColors.surface))),
            Positioned(left: 84, top: 76, child: Text('ID No. IRG-0000-0001', style: _type(AppTextSize.fine, FontWeight.w400, AppColors.brand100))),
            Positioned(
              left: 84,
              top: 96,
              child: Container(
                padding: const EdgeInsets.fromLTRB(5, 2, 8, 2),
                decoration: BoxDecoration(color: AppColors.emerald500, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_rounded, size: 13, color: AppColors.surface),
                    const SizedBox(width: 3),
                    Text('Verified', style: _type(AppTextSize.fine, FontWeight.w700, AppColors.surface)),
                  ],
                ),
              ),
            ),
            Positioned(left: 208, top: 59, width: 46, height: 46, child: CustomPaint(painter: _QrPainter())),
            Positioned(left: 196, top: 110, width: 70, child: Text('Signed QR', textAlign: TextAlign.center, style: _type(AppTextSize.fine, FontWeight.w400, AppColors.brand100))),
            // Light passing over the card.
            Positioned(
              left: sweep,
              top: -20,
              width: 60,
              height: 210,
              child: Transform(
                transform: Matrix4.skewX(-.32),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      AppColors.surface.withValues(alpha: 0),
                      AppColors.surface.withValues(alpha: .22),
                      AppColors.surface.withValues(alpha: 0),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A sample QR code: a fixed pattern and its three finder squares.
class _QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4)), Paint()..color = AppColors.surface);
    const n = 11;
    final c = (size.width - 8) / n;
    final ink = Paint()..color = AppColors.navy900;
    var s = 7;
    bool next() => (s = s * 16807 % 2147483647) / 2147483647 > .5;
    bool finder(int i, int j) => (i < 3 && j < 3) || (i < 3 && j > 7) || (i > 7 && j < 3);
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        if (finder(i, j)) continue;
        if (next()) canvas.drawRect(Rect.fromLTWH(4 + i * c, 4 + j * c, c, c), ink);
      }
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = c * .9
      ..color = AppColors.navy900;
    for (final (i, j) in const [(0, 0), (8, 0), (0, 8)]) {
      canvas.drawRect(Rect.fromLTWH(4 + i * c + c * .45, 4 + j * c + c * .45, c * 2.1, c * 2.1), ring);
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => false;
}

/// A label floating beside the card.
class _FloatChip extends StatelessWidget {
  const _FloatChip({required this.at, required this.icon, required this.label, required this.shown});

  final Offset at;
  final IconData icon;
  final String label;
  final double shown;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: at.dx,
      top: at.dy + 10 * (1 - shown),
      child: FractionalTranslation(
        translation: const Offset(-.5, 0),
        child: Opacity(
          opacity: shown,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.navy900.withValues(alpha: .85),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: AppColors.surface.withValues(alpha: .28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: AppColors.gold500),
                const SizedBox(width: 6),
                Text(label, style: _type(AppTextSize.helper, FontWeight.w700, AppColors.surface)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Page two ───────────────────────────────────────────────────────────────

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.title, required this.reference, required this.icon, required this.status, required this.pop});

  final String title;
  final String reference;
  final IconData icon;
  final AppStatus status;
  final double pop;

  @override
  Widget build(BuildContext context) {
    final style = status.style;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.navy950.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8))],
            ),
          ),
        ),
        Positioned(
          left: 14,
          top: 16,
          width: 40,
          height: 40,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.brand50, borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 21, color: AppColors.brand600),
          ),
        ),
        Positioned(left: 66, top: 22, right: 12, child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: _type(AppTextSize.body, FontWeight.w800, AppColors.navy900))),
        Positioned(left: 66, top: 42, child: Text(reference, style: _type(AppTextSize.fine, FontWeight.w400, AppColors.inkMuted))),
        Positioned(
          right: 12,
          top: -9,
          child: Transform.scale(
            scale: 1 + .15 * pop,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: style.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: style.dot.withValues(alpha: .35)),
              ),
              child: Text(status.label, style: _type(AppTextSize.fine, FontWeight.w700, style.foreground)),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Page three ─────────────────────────────────────────────────────────────

BoxDecoration _whiteCard() => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: AppColors.navy950.withValues(alpha: .35), blurRadius: 18, offset: const Offset(0, 8))],
    );

class _AdvisoryCard extends StatelessWidget {
  const _AdvisoryCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _whiteCard(),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 6,
            child: DecoratedBox(
              decoration: BoxDecoration(color: AppColors.rose600, borderRadius: BorderRadius.circular(3)),
            ),
          ),
          Positioned(left: 20, top: 12, child: Text('ADVISORY · BALITA', style: _type(AppTextSize.fine, FontWeight.w800, AppColors.rose600, spacing: 1))),
          Positioned(
            left: 20,
            top: 28,
            width: 220,
            child: Text('Typhoon advisory for Camarines Sur', maxLines: 2, style: _type(AppTextSize.body, FontWeight.w800, AppColors.navy900)),
          ),
          Positioned(left: 20, top: 66, child: Text('From the City · 5 min ago · sample', style: _type(AppTextSize.fine, FontWeight.w400, AppColors.inkMuted))),
          const Positioned(right: 14, top: 14, child: Icon(Icons.campaign_rounded, size: 24, color: AppColors.rose600)),
        ],
      ),
    );
  }
}

class _HotlinesCard extends StatelessWidget {
  const _HotlinesCard({required this.time});

  final double time;

  @override
  Widget build(BuildContext context) {
    final pulse = time <= 0 ? 0.0 : (time * 1.3) % 1;
    return DecoratedBox(
      decoration: _whiteCard().copyWith(color: AppColors.rose600),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 15,
            top: 15,
            width: 30,
            height: 30,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (pulse > 0)
                  Transform.scale(
                    scale: 1 + pulse * .7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface.withValues(alpha: .6 * (1 - pulse))),
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.surface.withValues(alpha: .2)),
                  child: const SizedBox.expand(child: Icon(Icons.phone_rounded, size: 17, color: AppColors.surface)),
                ),
              ],
            ),
          ),
          Positioned(left: 16, top: 56, child: Text('Hotlines', style: _type(AppTextSize.body, FontWeight.w800, AppColors.surface))),
          Positioned(left: 16, top: 75, child: Text('Call responders', style: _type(AppTextSize.fine, FontWeight.w400, AppColors.rose50))),
        ],
      ),
    );
  }
}

class _EvacuationCard extends StatelessWidget {
  const _EvacuationCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _whiteCard(),
      child: Stack(
        children: [
          const Positioned(
            left: 15,
            top: 15,
            width: 30,
            height: 30,
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.brand50),
              child: Icon(Icons.house_rounded, size: 17, color: AppColors.brand600),
            ),
          ),
          Positioned(left: 16, top: 56, child: Text('Evacuation', style: _type(AppTextSize.body, FontWeight.w800, AppColors.navy900))),
          Positioned(left: 16, top: 75, child: Text('Centres near you', style: _type(AppTextSize.fine, FontWeight.w400, AppColors.inkMuted))),
        ],
      ),
    );
  }
}
