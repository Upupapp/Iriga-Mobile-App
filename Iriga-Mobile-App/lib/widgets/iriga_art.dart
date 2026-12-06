import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/service_request.dart';

/// The 2026-12 visual language: **flat, modern SaaS** (owner, 2026-12-04:
/// "redesign the whole app, modern SaaS techniques"). It replaces the 2026-10
/// clay-and-glass look. The rules every primitive below follows:
///
/// - **Flat white surfaces on a quiet canvas.** A card is solid white with a
///   1px slate hairline and a tight, low shadow (Tailwind's `shadow-sm`), not
///   a gradient, a sheen or a lit rim.
/// - **Line icons in tinted chips.** The painted 3D icons are gone; each
///   [ClayGlyph] is a rounded line icon on a soft tint of its own tone.
/// - **Focus rings, not glows.** A focused field gets a brand-blue edge and a
///   3px soft ring, the way web SaaS products mark focus.
/// - **Colour carries meaning only.** Navy for structure, brand blue for
///   focus and links, Ribbon Yellow for the main action, status hues for
///   status — and nothing decorative.
///
/// The class names (GlassSurface, ClayTile, ClayIcon, NeuWell…) are kept so
/// every screen picks up the new look without changing a call site; read them
/// as "surface", "icon tile", "icon", "field well".

// ─── Surfaces ──────────────────────────────────────────────────────────────

/// The hairline every flat surface carries.
const Color _hairline = AppColors.slate200;

/// Tight, low elevation shared by every flat surface: a 1px contact shadow
/// and a soft 8px lift, both navy at low alpha (never a new colour).
List<BoxShadow> get _surfaceShadow => [
  BoxShadow(color: AppColors.navy900.withValues(alpha: 0.04), blurRadius: 2, offset: const Offset(0, 1)),
  BoxShadow(color: AppColors.navy900.withValues(alpha: 0.05), blurRadius: 12, offset: const Offset(0, 4), spreadRadius: -4),
];

/// A panel. On a light page it is a flat white surface with a hairline; on a
/// navy ground ([dark]) it is a translucent white sheet, blurred, so the
/// colour behind still reads through (sign-in, splash).
class GlassPanel extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final bool dark;
  final double blur;

  const GlassPanel({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding = EdgeInsets.zero,
    this.dark = false,
    this.blur = 18,
  });

  @override
  Widget build(BuildContext context) {
    if (!dark) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: borderRadius,
          border: Border.all(color: _hairline),
          boxShadow: _surfaceShadow,
        ),
        child: Padding(padding: padding, child: child),
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: AppColors.surface.withValues(alpha: 0.08),
            border: Border.all(color: AppColors.surface.withValues(alpha: 0.16)),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Tells a [ClayIcon] it sits in a [ClayTile], so it fills the tile with its
/// own tone instead of drawing its own round chip.
class _TileScope extends InheritedWidget {
  final double size;
  final double radius;
  const _TileScope({required this.size, required this.radius, required super.child});

  @override
  bool updateShouldNotify(_TileScope old) => old.size != size || old.radius != radius;
}

/// An icon tile: a rounded square tinted in its icon's tone (a [ClayIcon]
/// inside paints the tint), or a neutral brand tint around anything else.
/// Flat: no shadow, no highlight — a 1px edge of the tone keeps it crisp.
///
/// [warm] is kept for call sites; the tone now comes from the icon.
class ClayTile extends StatelessWidget {
  final Widget child;
  final double size;
  final double radius;
  final bool warm;

  const ClayTile({super.key, required this.child, this.size = 68, this.radius = 22, this.warm = false});

  /// Modern icon chips are squarer than the old pillows: a third of the side
  /// at most, never fully round unless asked for.
  double get _radius => radius >= size / 2 ? size / 2 : math.min(radius, size * 0.30);

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(_radius);
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          color: warm ? AppColors.gold50 : AppColors.brand50,
          border: Border.all(color: warm ? AppColors.gold200 : AppColors.brand100),
        ),
        child: _TileScope(size: size, radius: _radius, child: Center(child: child)),
      ),
    );
  }
}

/// The card surface: flat white, a 1px slate hairline, a tight low shadow,
/// rounded 16. [tint] washes the card faintly in a tone (an alert's red, a
/// notification's own colour) and tints its edge to match.
///
/// [GlassSurface.glass] and [GlassSurface.frosted] are the same flat card
/// since the 2026-12 redesign; the names stay so call sites still say what
/// they meant. [blur] only matters over a coloured ground.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool blur;

  /// A soft wash of this tone (a 50-step shade) across the card.
  final Color? tint;

  /// Kept for call sites: an alert set this and [tint] to its own red.
  final Color? tintEnd;

  /// The edge colour; null is the slate hairline (or [tint]'s edge).
  final Color? rim;

  /// How solid the card is, 1 being opaque white.
  final double opacity;

  final double tintAlpha;
  final double tintEndAlpha;

  /// A coloured lift beneath (an emphasised card); null is the neutral one.
  final Color? glow;

  final double baseAlpha;

  final bool glass;

  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.blur = false,
    this.tint,
    this.tintEnd,
    this.rim,
    this.opacity = 1,
    this.tintAlpha = 0.95,
    this.tintEndAlpha = 0.94,
    this.glow,
    this.baseAlpha = 0.98,
  }) : glass = false;

  const GlassSurface.glass({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.blur = false,
    this.tint,
    this.tintEnd,
    this.rim,
    this.glow,
  })  : glass = true,
        opacity = 1,
        baseAlpha = 0.92,
        tintAlpha = 0.86,
        tintEndAlpha = 0.84;

  const GlassSurface.frosted({
    super.key,
    required this.child,
    this.radius = 16,
    this.padding = EdgeInsets.zero,
    this.rim,
    this.glow,
  })  : blur = false,
        glass = false,
        tint = null,
        tintEnd = null,
        opacity = 1,
        baseAlpha = 0.98,
        tintAlpha = 0.95,
        tintEndAlpha = 0.94;

  /// The standard flat-surface elevation.
  static List<BoxShadow> get shadow => _surfaceShadow;

  /// Identical since 2026-12: every card sits at one height.
  static List<BoxShadow> get glassShadow => _surfaceShadow;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final tone = tint ?? tintEnd;
    // A tint is a 50-step shade (rose50, emerald50…): laid at 70% over
    // white, it reads as a soft wash rather than a coloured block.
    final fill = tone == null
        ? AppColors.surface.withValues(alpha: opacity)
        : Color.lerp(AppColors.surface, tone, 0.7)!.withValues(alpha: opacity);
    final edge = rim != null ? rim!.withValues(alpha: 0.35) : _hairline;
    Widget body = DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: r),
      child: Padding(padding: padding, child: child),
    );
    if (blur && opacity < 1) {
      body = BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12), child: body);
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: glow == null
            ? _surfaceShadow
            : [
                BoxShadow(color: glow!.withValues(alpha: 0.14), blurRadius: 16, offset: const Offset(0, 6), spreadRadius: -6),
                BoxShadow(color: AppColors.navy900.withValues(alpha: 0.04), blurRadius: 2, offset: const Offset(0, 1)),
              ],
      ),
      position: DecorationPosition.background,
      child: ClipRRect(
        borderRadius: r,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(borderRadius: r, border: Border.all(color: edge)),
          child: body,
        ),
      ),
    );
  }
}

/// Wraps a platform's page transition so every page paints the canvas
/// beneath itself (scaffolds are clear in the theme). Painted inside the
/// route, so a page that slides over another is opaque.
class BackdropPageTransitionsBuilder extends PageTransitionsBuilder {
  final PageTransitionsBuilder inner;
  const BackdropPageTransitionsBuilder(this.inner);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions(route, context, animation, secondaryAnimation, GlassBackdrop(child: child));
  }
}

/// The page canvas behind every screen ([SoftBackdropPainter]): Mist with a
/// faint blue wash and two silk-line ribbons.
class GlassBackdrop extends StatelessWidget {
  final Widget child;
  const GlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: SoftBackdropPainter()))),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// A field well: a flat white field with a slate edge. Focused, the edge
/// turns brand blue with a soft 3px ring around it; in error, red with a red
/// ring. No sunken shading.
class NeuWell extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool focused;
  final bool error;

  const NeuWell({
    super.key,
    required this.child,
    this.radius = 12,
    this.padding = EdgeInsets.zero,
    this.focused = false,
    this.error = false,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(math.min(radius, 12));
    final edge = error ? AppColors.rose500 : (focused ? AppColors.brand500 : AppColors.slate300);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        borderRadius: r,
        color: AppColors.surface,
        border: Border.all(color: edge, width: focused || error ? 1.5 : 1),
        boxShadow: [
          if (focused || error)
            BoxShadow(color: (error ? AppColors.rose500 : AppColors.brand500).withValues(alpha: 0.16), spreadRadius: 3)
          else
            BoxShadow(color: AppColors.navy900.withValues(alpha: 0.03), blurRadius: 2, offset: const Offset(0, 1)),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// The navy header band of a form wizard: flat Iriga Navy flowing on from a
/// navy app bar, rounded at the bottom, holding the stepper.
class NavyBand extends StatelessWidget {
  final Widget child;
  const NavyBand({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        color: AppColors.navy900,
      ),
      child: child,
    );
  }

  /// The matching app bar: navy, white title and icons, light status bar.
  static AppBar appBar({required Widget title, List<Widget>? actions, Widget? leading}) => AppBar(
    title: title,
    actions: actions,
    leading: leading,
    backgroundColor: AppColors.navy900,
    foregroundColor: AppColors.surface,
    iconTheme: const IconThemeData(color: AppColors.surface),
    titleTextStyle: AppTypography.h3.copyWith(fontWeight: FontWeight.w700, color: AppColors.surface),
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarColor: AppColors.clear,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
}

/// The padding inside a wizard's form card: roomy on a normal phone,
/// tighter on a narrow one, where every point goes to the fields.
EdgeInsets wizardCardPadding(BuildContext context) =>
    EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 14 : 20);

/// The success moment: a green check in concentric soft rings.
class SuccessIllustration extends StatelessWidget {
  final double size;
  const SuccessIllustration({super.key, this.size = 120});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size * 1.4,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 1.4,
            height: size * 1.4,
            decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald50.withValues(alpha: 0.6)),
          ),
          Container(
            width: size * 1.1,
            height: size * 1.1,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald50),
          ),
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.emerald700),
            child: Semantics(
              label: 'Success',
              image: true,
              child: Icon(Icons.check_rounded, color: AppColors.surface, size: size * 0.46),
            ),
          ),
        ],
      ),
    );
  }
}

/// The loading state: a slim brand-blue spinner on a slate track.
class IrigaLoader extends StatelessWidget {
  final double size;
  const IrigaLoader({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Padding(
        padding: EdgeInsets.all(size * 0.22),
        child: const CircularProgressIndicator(strokeWidth: 3, color: AppColors.brand500, backgroundColor: AppColors.slate200),
      ),
    );
  }
}

/// The icon at the head of a request row: a document for Dokyu, a heart for
/// Tulong, a shield for an incident report.
class RequestClayIcon extends StatelessWidget {
  final ServiceCategory category;
  const RequestClayIcon(this.category, {super.key});

  @override
  Widget build(BuildContext context) {
    final glyph = switch (category) {
      ServiceCategory.tulong => ClayGlyph.heart,
      ServiceCategory.sakunaIncident => ClayGlyph.shield,
      _ => ClayGlyph.document,
    };
    return ClayTile(size: 42, radius: 12, child: ClayIcon(glyph, size: 24));
  }
}

/// A status icon for a dialog, a notification or an empty/error state. Its
/// tone carries the meaning, and the glyph says it again, so colour is never
/// the only signal.
class ClayBadge extends StatelessWidget {
  final ClayGlyph glyph;
  final double size;
  const ClayBadge(this.glyph, {super.key, this.size = 56});

  @override
  Widget build(BuildContext context) => ClayIcon(glyph, size: size);
}

// ─── Icons ─────────────────────────────────────────────────────────────────

enum ClayGlyph { document, heart, folder, pin, megaphone, building, shield, card, bell, check, warning, info, camera, box, search, person, error, calendar }

/// A glyph's tone: the tint behind it and the ink it is drawn in.
class GlyphTone {
  final Color tint;
  final Color edge;
  final Color ink;
  const GlyphTone(this.tint, this.edge, this.ink);

  static const brand = GlyphTone(AppColors.brand50, AppColors.brand100, AppColors.brand600);
  static const navy = GlyphTone(AppColors.brand50, AppColors.brand100, AppColors.navy800);
  static const green = GlyphTone(AppColors.emerald50, AppColors.emerald50, AppColors.emerald700);
  static const gold = GlyphTone(AppColors.gold50, AppColors.gold200, AppColors.gold700);
  static const amber = GlyphTone(AppColors.amber50, AppColors.gold100, AppColors.amber700);
  static const red = GlyphTone(AppColors.rose50, AppColors.rose50, AppColors.rose600);
  static const slate = GlyphTone(AppColors.slate100, AppColors.slate200, AppColors.slate600);
}

extension ClayGlyphStyle on ClayGlyph {
  IconData get icon => switch (this) {
    ClayGlyph.document => Icons.description_rounded,
    ClayGlyph.heart => Icons.volunteer_activism_rounded,
    ClayGlyph.folder => Icons.folder_rounded,
    ClayGlyph.pin => Icons.location_on_rounded,
    ClayGlyph.megaphone => Icons.campaign_rounded,
    ClayGlyph.building => Icons.account_balance_rounded,
    ClayGlyph.shield => Icons.shield_rounded,
    ClayGlyph.card => Icons.badge_rounded,
    ClayGlyph.bell => Icons.notifications_rounded,
    ClayGlyph.check => Icons.check_circle_rounded,
    ClayGlyph.warning => Icons.warning_rounded,
    ClayGlyph.info => Icons.info_rounded,
    ClayGlyph.camera => Icons.photo_camera_rounded,
    ClayGlyph.box => Icons.inbox_rounded,
    ClayGlyph.search => Icons.search_rounded,
    ClayGlyph.person => Icons.person_rounded,
    ClayGlyph.error => Icons.error_rounded,
    ClayGlyph.calendar => Icons.event_rounded,
  };

  /// Only glyphs that carry a meaning keep their own colour: done is green,
  /// a warning amber, an error or an emergency red. Every other glyph takes
  /// the welcome screen's blue and gold ([IrigaIconTile]).
  GlyphTone get tone => switch (this) {
    ClayGlyph.check => GlyphTone.green,
    ClayGlyph.warning => GlyphTone.amber,
    ClayGlyph.shield || ClayGlyph.error => GlyphTone.red,
    _ => GlyphTone.brand,
  };
}

/// The app's icon tile (owner, 2026-12-06): the welcome screen's colours on a
/// light card. A white-to-brand-50 wash, a brand hairline, a filled icon in
/// Iriga blue and, from 56 pt up, the gold top rule of the welcome animation's
/// Digital ID card. [round] makes it a circle (no rule). The icon is always
/// centred and whole: a tile must read at a glance.
class IrigaIconTile extends StatelessWidget {
  final IconData icon;
  final double size;
  final double? radius;
  final double? iconSize;
  final bool round;
  final GlyphTone tone;
  final bool lifted;

  const IrigaIconTile({
    super.key,
    required this.icon,
    this.size = 60,
    this.radius,
    this.iconSize,
    this.round = false,
    this.tone = GlyphTone.brand,
    this.lifted = false,
  });

  @override
  Widget build(BuildContext context) {
    final brand = identical(tone, GlyphTone.brand);
    final ink = brand ? AppColors.brand600 : tone.ink;
    final r = round ? size / 2 : (radius ?? math.min(18.0, size * 0.30));
    final rule = brand && !round && size >= 56;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        boxShadow: lifted ? [BoxShadow(color: ink.withValues(alpha: .14), blurRadius: 14, offset: const Offset(0, 6))] : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(r),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: brand ? const [AppColors.surface, AppColors.brand50] : [AppColors.surface, tone.tint],
            ),
            border: Border.all(color: brand ? AppColors.brand300.withValues(alpha: .45) : tone.edge),
            borderRadius: BorderRadius.circular(r),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (rule)
                const Positioned(left: 0, right: 0, top: 0, height: 4, child: ColoredBox(color: AppColors.gold500)),
              Icon(icon, size: iconSize ?? (size * 0.53).clamp(16.0, 44.0), color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// A glyph as an [IrigaIconTile]. Inside a [ClayTile] it fills the tile (a
/// rounded square); on its own it is a round chip.
class ClayIcon extends StatelessWidget {
  final ClayGlyph glyph;
  final double size;
  final String? semanticLabel;

  const ClayIcon(this.glyph, {super.key, this.size = 40, this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_TileScope>();
    final Widget icon = scope != null
        ? IrigaIconTile(
            icon: glyph.icon,
            tone: glyph.tone,
            size: scope.size,
            radius: scope.radius,
            round: scope.radius >= scope.size / 2,
          )
        : IrigaIconTile(icon: glyph.icon, tone: glyph.tone, size: size, round: true);
    if (semanticLabel == null) return ExcludeSemantics(child: icon);
    return Semantics(label: semanticLabel, image: true, child: icon);
  }
}

/// Fills [path] as a clay object: drop shadow, gradient body, an inner shade
/// along the lower-right edge and a soft highlight at the upper-left.
void clay(Canvas canvas, Path path, List<Color> colors, {bool shadow = true}) {
  final b = path.getBounds();
  final k = b.shortestSide;
  if (shadow) {
    canvas.drawPath(
      path.shift(Offset(k * 0.04, k * 0.10)),
      Paint()
        ..color = colors.last.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, k * 0.10),
    );
  }
  canvas.drawPath(
    path,
    Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors).createShader(b),
  );
  canvas.save();
  canvas.clipPath(path);
  canvas.drawPath(
    path.shift(Offset(-k * 0.08, -k * 0.08)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = k * 0.22
      ..color = colors.last.withValues(alpha: 0.45)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, k * 0.08),
  );
  final glow = Rect.fromLTWH(b.left + b.width * 0.06, b.top + b.height * 0.04, b.width * 0.62, b.height * 0.42);
  canvas.drawOval(
    glow,
    Paint()
      ..shader = RadialGradient(
        colors: [AppColors.surface.withValues(alpha: 0.55), AppColors.surface.withValues(alpha: 0)],
      ).createShader(glow),
  );
  canvas.restore();
}

/// A four-pointed gold sparkle.
void sparkle(Canvas canvas, Offset c, double r) {
  final path = Path()
    ..moveTo(c.dx, c.dy - r)
    ..quadraticBezierTo(c.dx + r * 0.18, c.dy - r * 0.18, c.dx + r, c.dy)
    ..quadraticBezierTo(c.dx + r * 0.18, c.dy + r * 0.18, c.dx, c.dy + r)
    ..quadraticBezierTo(c.dx - r * 0.18, c.dy + r * 0.18, c.dx - r, c.dy)
    ..quadraticBezierTo(c.dx - r * 0.18, c.dy - r * 0.18, c.dx, c.dy - r)
    ..close();
  canvas.drawPath(path, Paint()..color = AppColors.gold400);
}

/// The soft contact shadow an object casts on the ground.
void floorShadow(Canvas canvas, Rect r) {
  canvas.drawOval(
    r,
    Paint()
      ..color = AppColors.navy900.withValues(alpha: 0.22)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r.height * 0.6),
  );
}

// ─── Scenes ────────────────────────────────────────────────────────────────

/// The design's opening scene: a deep navy sky, a gold sun with rays and
/// glow, rolling navy hills, a sweeping gold ribbon and (optionally) the
/// municipal hall, all as clay. [sun] and [ground] are fractions of the
/// height; [hall] places the building's base centre.
class IrigaScenePainter extends CustomPainter {
  final double sun;
  final double ground;
  final bool showHall;
  final double hallWidth;
  final double progress;

  /// Only the gold ribbon and the ground in front of it, over a transparent
  /// canvas: laid over a photo so the card keeps its signature sweep.
  final bool foregroundOnly;

  /// Horizontal centre of the hall (and of the sun, unless [sunX] is set),
  /// as a fraction of the width.
  final double focusX;
  final double? sunX;
  final double sunScale;

  const IrigaScenePainter({
    this.focusX = 0.5,
    this.sunX,
    this.sunScale = 1,
    this.sun = 0.22,
    this.ground = 0.78,
    this.showHall = true,
    this.hallWidth = 0.62,
    this.progress = 1,
    this.foregroundOnly = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final gy = size.height * ground;
    if (!foregroundOnly) _paintBackground(canvas, size, rect, gy);
    _paintForeground(canvas, size, rect, gy);
  }

  void _paintBackground(Canvas canvas, Size size, Rect rect, double gy) {
    final w = size.width, h = size.height;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.navy950, AppColors.navy800, AppColors.brand800],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );

    // Two soft swells across the sky, as in the design's opening screen.
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.10)
        ..cubicTo(w * 0.30, h * 0.02, w * 0.45, h * 0.40, w * 0.05, h * 0.62)
        ..lineTo(0, h * 0.62)
        ..close(),
      Paint()..color = AppColors.brand700.withValues(alpha: 0.28),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.30)
        ..cubicTo(w * 0.70, h * 0.36, w * 0.62, h * 0.60, w, h * 0.70)
        ..close(),
      Paint()..color = AppColors.brand600.withValues(alpha: 0.18),
    );

    // Sun: glow, rays, then the disc.
    final sunC = Offset(w * (sunX ?? focusX), h * sun);
    final sunR = math.min(w * 0.12, h * 0.11) * sunScale;
    final glow = Rect.fromCircle(center: sunC, radius: sunR * 3.4);
    canvas.drawCircle(
      sunC,
      sunR * 3.4,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.gold300.withValues(alpha: 0.30 * progress), AppColors.brand500.withValues(alpha: 0.10 * progress), AppColors.navy900.withValues(alpha: 0)],
          stops: const [0, 0.45, 1],
        ).createShader(glow),
    );
    final ray = Paint()
      ..color = AppColors.gold400.withValues(alpha: progress)
      ..strokeWidth = sunR * 0.28
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final a = math.pi + (i + 0.5) * math.pi / 7;
      final from = sunC + Offset(math.cos(a), math.sin(a)) * sunR * 1.45;
      final to = sunC + Offset(math.cos(a), math.sin(a)) * sunR * (1.45 + 0.55 * progress);
      canvas.drawLine(from, to, ray);
    }
    clay(canvas, Path()..addOval(Rect.fromCircle(center: sunC, radius: sunR)), const [AppColors.gold300, AppColors.gold500]);

    // Hills behind the hall.
    final back = Path()
      ..moveTo(0, gy - h * 0.10)
      ..cubicTo(w * 0.25, gy - h * 0.20, w * 0.55, gy - h * 0.02, w, gy - h * 0.14)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(back, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.navy700, AppColors.navy900]).createShader(rect));

    if (showHall) {
      paintMunicipalHall(canvas, Offset(w * focusX, gy + h * 0.02), w * hallWidth);
    }
  }

  void _paintForeground(Canvas canvas, Size size, Rect rect, double gy) {
    final w = size.width, h = size.height;
    // The gold ribbon sweeping across the foreground.
    final ribbon = Path()
      ..moveTo(0, gy - h * 0.02)
      ..cubicTo(w * 0.30, gy + h * 0.10, w * 0.55, gy - h * 0.06, w, gy + h * 0.04)
      ..lineTo(w, gy + h * 0.10)
      ..cubicTo(w * 0.55, gy + h * 0.02, w * 0.30, gy + h * 0.18, 0, gy + h * 0.06)
      ..close();
    clay(canvas, ribbon, const [AppColors.gold300, AppColors.gold500], shadow: true);

    final front = Path()
      ..moveTo(0, gy + h * 0.06)
      ..cubicTo(w * 0.30, gy + h * 0.18, w * 0.55, gy + h * 0.02, w, gy + h * 0.10)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.brand700, AppColors.navy800]).createShader(rect));
  }

  @override
  bool shouldRepaint(IrigaScenePainter old) =>
      old.focusX != focusX || old.sunX != sunX || old.sunScale != sunScale || old.sun != sun || old.ground != ground || old.showHall != showHall || old.progress != progress || old.hallWidth != hallWidth || old.foregroundOnly != foregroundOnly;
}

/// The municipal hall as a clay model: steps, white columns, a navy
/// pediment, a gold-domed cupola with the flag, and two round trees.
/// [base] is the centre of its lowest step; [width] its overall width.
void paintMunicipalHall(Canvas canvas, Offset base, double width) {
  final u = width / 100;
  Rect r(double l, double t, double rr, double b) => Rect.fromLTRB(base.dx + l * u, base.dy + t * u, base.dx + rr * u, base.dy + b * u);
  RRect rr(double l, double t, double ri, double b, double rad) => RRect.fromRectAndRadius(r(l, t, ri, b), Radius.circular(rad * u));
  const white = [AppColors.surface, AppColors.slate300];

  floorShadow(canvas, r(-52, -6, 52, 6));

  // Trees either side.
  for (final x in [-44.0, 44.0]) {
    clay(canvas, Path()..addRRect(rr(x - 1.5, -14, x + 1.5, 0, 1)), const [AppColors.amber700, AppColors.orange700], shadow: false);
    clay(canvas, Path()..addOval(Rect.fromCircle(center: Offset(base.dx + x * u, base.dy - 20 * u), radius: 10 * u)), const [AppColors.green500, AppColors.green700]);
  }

  // Steps and body.
  clay(canvas, Path()..addRRect(rr(-40, -6, 40, 0, 1.5)), const [AppColors.slate100, AppColors.slate400]);
  clay(canvas, Path()..addRRect(rr(-36, -11, 36, -5, 1.5)), white, shadow: false);
  clay(canvas, Path()..addRRect(rr(-34, -42, 34, -10, 2)), const [AppColors.slate50, AppColors.slate300]);
  for (final x in [-28.0, -16.0, -4.0, 8.0, 20.0]) {
    clay(canvas, Path()..addRRect(rr(x, -40, x + 6, -11, 2)), white, shadow: false);
  }
  // Door.
  clay(canvas, Path()..addRRect(rr(-3.5, -24, 3.5, -11, 3)), const [AppColors.brand500, AppColors.navy800], shadow: false);

  // Architrave and pediment.
  clay(canvas, Path()..addRRect(rr(-38, -47, 38, -41, 1.5)), white);
  final ped = Path()
    ..moveTo(base.dx - 40 * u, base.dy - 47 * u)
    ..lineTo(base.dx, base.dy - 62 * u)
    ..lineTo(base.dx + 40 * u, base.dy - 47 * u)
    ..close();
  clay(canvas, ped, const [AppColors.brand500, AppColors.navy800]);

  // Cupola, gold dome and flag.
  clay(canvas, Path()..addRRect(rr(-8, -72, 8, -58, 2)), white);
  clay(canvas, Path()..addArc(r(-9, -82, 9, -64), math.pi, math.pi), const [AppColors.gold300, AppColors.gold600]);
  final pole = Paint()
    ..color = AppColors.slate300
    ..strokeWidth = 1.2 * u;
  canvas.drawLine(Offset(base.dx, base.dy - 81 * u), Offset(base.dx, base.dy - 96 * u), pole);
  final flag = Path()
    ..moveTo(base.dx + 0.6 * u, base.dy - 96 * u)
    ..quadraticBezierTo(base.dx + 8 * u, base.dy - 98 * u, base.dx + 14 * u, base.dy - 93 * u)
    ..quadraticBezierTo(base.dx + 8 * u, base.dy - 91 * u, base.dx + 0.6 * u, base.dy - 89 * u)
    ..close();
  clay(canvas, flag, const [AppColors.surface, AppColors.brand200], shadow: false);
}

/// The page ground behind every screen: quiet by design (2026-10
/// refinement). Light blue-gray (slate-100) with only a breath of brand blue
/// at the top. It used to carry drifting gold, blue, purple and sky blobs,
/// and with translucent cards over it everything blended together; strong
/// gradients now live only in the branded areas (splash, onboarding, the
/// Home hero, banners, the wizard header).
class SoftBackdropPainter extends CustomPainter {
  const SoftBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;
    // The Mist ground (2026-12 redesign).
    canvas.drawRect(rect, Paint()..color = AppColors.background);

    // A touch of colour (owner, 2026-12-06: "a slight detail at the
    // background, a gradient or a flowing wave"): a faint Iriga Blue wash
    // from the top right, and two ribbons of fine lines flowing across, as
    // if drawn in silk. Quiet on purpose: it shows in the gaps between
    // white cards and never behind text at a strength that costs contrast.
    final wash = Rect.fromCircle(center: Offset(w * 1.05, -h * 0.05), radius: w * 1.1);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.brand100.withValues(alpha: 0.75), AppColors.brand100.withValues(alpha: 0)],
        ).createShader(wash),
    );

    paintSilkRibbon(
      canvas,
      w,
      // Upper edge and lower edge of the ribbon, as (start, c1, c2, end) heights.
      top: [h * 0.16, h * 0.02, h * 0.30, h * 0.10],
      bottom: [h * 0.26, h * 0.20, h * 0.40, h * 0.24],
      color: AppColors.brand400,
      alpha: 0.24,
    );
    paintSilkRibbon(
      canvas,
      w,
      top: [h * 0.80, h * 0.70, h * 0.92, h * 0.74],
      bottom: [h * 0.88, h * 0.86, h * 0.98, h * 0.84],
      color: AppColors.brand400,
      alpha: 0.18,
    );
  }

  @override
  bool shouldRepaint(SoftBackdropPainter old) => false;
}

/// Fine lines spread between two cubic curves across the full width,
/// strongest in the middle of the ribbon and fading at its edges.
void paintSilkRibbon(
  Canvas canvas,
  double w, {
  required List<double> top,
  required List<double> bottom,
  required Color color,
  required double alpha,
}) {
  const lines = 26;
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..isAntiAlias = true;
  for (var i = 0; i <= lines; i++) {
    final t = i / lines;
    double at(int k) => top[k] + (bottom[k] - top[k]) * t;
    // A slight sway per line, so the ribbon twists instead of stacking.
    final sway = (t - 0.5) * w * 0.12;
    final edge = 1 - (2 * t - 1).abs(); // 0 at the edges, 1 in the middle
    paint.color = color.withValues(alpha: alpha * (0.35 + 0.65 * edge));
    canvas.drawPath(
      Path()
        ..moveTo(-w * 0.05, at(0))
        ..cubicTo(w * 0.30 + sway, at(1), w * 0.62 - sway, at(2), w * 1.05, at(3)),
      paint,
    );
  }
}
