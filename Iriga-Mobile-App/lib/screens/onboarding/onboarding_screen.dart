import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../main.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_haptics.dart';
import '../../theme/app_typography.dart';
import '../../utils/ambient_motion.dart';
import '../../utils/fade_page_route.dart';
import '../../utils/iriga_seal.dart';
import '../../widgets/gold_action_button.dart';
import '../../widgets/seal_badge.dart';
import '../splash/opening_film.dart';
import '../splash/opening_stage.dart';
import 'onboarding_page_data.dart';
import 'onboarding_stage.dart';

import '../../l10n/tr.dart';

/// How far the onboarding headline and wordmark follow the system text size.
const headlineMaxTextScale = 1.4;
const wordmarkMaxTextScale = 1.5;

/// The wordmark beside the seal, on one line (owner, 2026-12-02).
const onboardingBrandLines = 'Lungsod ng Iriga';

/// The three welcome screens, shown after the every-launch [SplashScreen]
/// whenever no one is signed in.
///
/// The owner's pick of 2026-12-04, "the app in hand": the opening film's navy
/// stage stays, and each page shows a real piece of the app floating in 3D
/// ([OnboardingIllustration]) over a gold line, a two-line headline (the
/// second line gold) and one sentence, then the page dots and a gold Next /
/// Get Started.
///
/// **The hand-off.** With [fromOpening] the screen opens on the film's own
/// last frame ([OpeningStage]): the name and motto drop away, and the seal
/// keeps turning like the film's coin and lands on the Digital ID card as the
/// card swings in, becoming the card's seal. The header, the copy and the
/// controls follow. Without it (or under reduce motion) the page is simply
/// there.
///
/// Pages change by cross-fade: the picture fades into the next, which plays
/// its own entrance, and the copy fades with an 18px rise. A horizontal swipe
/// anywhere turns the page, as do Next and the dots. Skip leaves the last
/// page (a Skip that does nothing the reader wants should not be focusable or
/// announced), Back steps back a page, the headline caps at 1.4x text, the
/// dots have 44pt tap targets, and everything decorative stops under reduce
/// motion ([AmbientMotion]). Skip and Get Started both lead to `AuthGate`,
/// which replaces this route.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.fromOpening = false});

  /// Whether the opening film has just handed over, so the screen starts on
  /// its last frame and plays the hand-off.
  final bool fromOpening;

  /// The hand-off's length.
  static const handOffSeconds = 1.4;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  int _page = 0;

  /// False for the first frame, so page one rises in as the screen opens.
  bool _entered = false;
  bool _finishing = false;
  bool _started = false;
  bool _reduce = false;

  /// Seconds since the screen opened, for the ambient motion. Advanced by a
  /// ticker only while [AmbientMotion] allows it.
  final _clock = ValueNotifier<double>(0);
  late final Ticker _ambient = createTicker((elapsed) => _clock.value = elapsed.inMicroseconds / 1e6);

  /// The hand-off from the film: 0 to 1 over [OnboardingScreen.handOffSeconds].
  late final AnimationController _handOff = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: (OnboardingScreen.handOffSeconds * 1000).round()),
    value: widget.fromOpening ? 0 : 1,
  );

  /// The current page's own entrance: seconds since it arrived, as 0 to 1
  /// over [_pageSeconds].
  static const _pageSeconds = 1.8;
  late final AnimationController _arrival = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  /// When, in the hand-off, page one's copy and picture start coming in.
  static const _copyFrom = .75;

  Offset? _pointerDown;

  @override
  void initState() {
    super.initState();
    _handOff.addListener(() {
      if (!_arrival.isAnimating && _arrival.value == 0 && _handOffTime >= _copyFrom) _arrival.forward(from: 0);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entered = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ambient = AmbientMotion.of(context);
    if (ambient && !_ambient.isActive) {
      _ambient.start();
    } else if (!ambient && _ambient.isActive) {
      _ambient.stop();
      _clock.value = 0;
    }
    if (_started) return;
    _started = true;
    _reduce = MediaQuery.disableAnimationsOf(context);
    if (_reduce) {
      _handOff.value = 1;
      _arrival.value = 1;
    } else if (widget.fromOpening) {
      // Not yet: the first frames pay for the picture's first paint (its
      // shaders and layers), and a clock already running would spend the
      // flight in that stall. The seal holds the film's last frame meanwhile.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _handOff.forward();
        });
        WidgetsBinding.instance.scheduleFrame();
      });
    } else {
      _arrival.forward(from: 0);
    }
    precacheImage(ResizeImage(const AssetImage(irigaSealAsset), width: SealBadge.cacheWidth(context)), context);
  }

  @override
  void dispose() {
    _ambient.dispose();
    _clock.dispose();
    _handOff.dispose();
    _arrival.dispose();
    super.dispose();
  }

  double get _handOffTime => _handOff.value * OnboardingScreen.handOffSeconds;

  bool get _isLast => _page == onboardingScenes.length - 1;

  void _finish() {
    if (_finishing) return;
    // Nothing is saved: the pages open the app again for as long as no one
    // is signed in.
    setState(() => _finishing = true);
    // pushReplacement: AuthGate becomes the new root route, the same
    // invariant SplashScreen's own handoff preserves (see its doc comment).
    Navigator.of(context).pushReplacement(fadePageRoute(const AuthGate()));
  }

  void _go(int page) {
    final target = page.clamp(0, onboardingScenes.length - 1);
    if (target == _page || _finishing) return;
    AppHaptics.selection();
    setState(() => _page = target);
    if (_reduce) {
      _arrival.value = 1;
    } else {
      _arrival.forward(from: 0);
    }
  }

  void _next() {
    if (_isLast) {
      AppHaptics.medium();
      _finish();
      return;
    }
    _go(_page + 1);
  }

  void _skip() {
    AppHaptics.light();
    _finish();
  }

  /// A swipe: more than 48 across, and clearly more across than down, so
  /// scrolling the copy never turns the page.
  void _onPointerUp(PointerUpEvent e) {
    final start = _pointerDown;
    _pointerDown = null;
    if (start == null) return;
    final d = e.position - start;
    if (d.dx.abs() > 48 && d.dx.abs() > d.dy.abs() * 1.3) {
      if (d.dx < 0 && !_isLast) _go(_page + 1);
      if (d.dx > 0 && _page > 0) _go(_page - 1);
    }
  }

  /// The tallest page's copy at [width], as [_Pane] lays it out.
  static double _copyHeight(BuildContext context, double width, double gap) {
    final scaler = MediaQuery.textScalerOf(context);
    double measure(InlineSpan text, TextScaler scale) {
      final painter = TextPainter(text: text, textDirection: TextDirection.ltr, textScaler: scale)..layout(maxWidth: width);
      final h = painter.height;
      painter.dispose();
      return h;
    }

    final headlineScale = scaler.clamp(maxScaleFactor: headlineMaxTextScale);
    var tallest = 0.0;
    for (final scene in onboardingScenes) {
      final h = measure(TextSpan(text: scene.eyebrow.toUpperCase(), style: _Pane.eyebrowStyle), scaler) +
          measure(TextSpan(text: scene.headline, style: AppTypography.onboardingHeadline), headlineScale) +
          measure(TextSpan(text: scene.subtext, style: AppTypography.onboardingBody), scaler) +
          2 * gap;
      tallest = math.max(tallest, h);
    }
    return tallest;
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    double vh(double percent, double lo, double hi) => (screen.height * percent / 100).clamp(lo, hi);

    // The layout is fixed above the copy, so the hand-off can find the card.
    final contentWidth = math.min(screen.width, 480.0);
    final headerTop = pad.top + 8;
    const headerHeight = 56.0;
    final stageTop = headerTop + headerHeight;
    // The picture takes up to 42% of what is below the header, and gives
    // way to the words: on a small phone at large text, the copy (measured)
    // and the controls keep their room and the picture shrinks.
    final below = screen.height - stageTop;
    final controls = 44 + math.max(0.0, vh(1.2, 6, 10) - 10) + vh(6.4, 50, 56) + vh(2.6, 16, 22) + pad.bottom;
    final copy = _copyHeight(context, contentWidth - 48, vh(1.1, 6, 10)) + 12;
    final stageHeight = math.min(below * .42, below - controls - copy).clamp(96.0, 340.0);
    final stageRect = Rect.fromLTWH((screen.width - contentWidth) / 2, stageTop, contentWidth, stageHeight);

    // Android's back button on page 2 or 3 steps back a page, and leaves
    // onboarding only from the first.
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _go(_page - 1);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppColors.navy900,
          body: AnimatedBuilder(
            animation: _handOff,
            builder: (context, _) {
              final s = _handOffTime;
              final handingOff = s < OnboardingScreen.handOffSeconds;
              final controlsIn = seg(s, .7, 1.15);
              final copyIn = _entered && s >= _copyFrom;
              return Stack(
                fit: StackFit.expand,
                children: [
                  StageCover(child: CustomPaint(painter: OpeningBackdropPainter(vignette: lerpD(1, .35, seg(s, .2, .9))))),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Listener(
                        behavior: HitTestBehavior.translucent,
                        onPointerDown: (e) => _pointerDown = e.position,
                        onPointerUp: _onPointerUp,
                        onPointerCancel: (_) => _pointerDown = null,
                        child: Column(
                          children: [
                            SizedBox(height: headerTop),
                            SizedBox(
                              height: headerHeight,
                              child: Opacity(
                                opacity: seg(s, .65, 1.05),
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 22, right: 12),
                                  child: _Header(onSkip: _isLast || _finishing ? null : _skip),
                                ),
                              ),
                            ),
                            SizedBox(
                              key: const Key('onboarding_stage'),
                              height: stageHeight,
                              width: double.infinity,
                              child: _Stage(
                                page: _page,
                                arrival: _arrival,
                                clock: _clock,
                                handOff: s,
                                reduce: _reduce,
                              ),
                            ),
                            Expanded(
                              child: Opacity(
                                opacity: controlsIn,
                                child: Transform.translate(
                                  offset: Offset(0, 16 * (1 - easeOutCubic(controlsIn))),
                                  child: Column(
                                    children: [
                                      // Only the copy scrolls (at very large text on
                                      // a small phone); the dots and the button stay
                                      // put at the bottom.
                                      Expanded(
                                        child: Align(
                                          alignment: const Alignment(0, -.4),
                                          child: SingleChildScrollView(
                                            padding: const EdgeInsets.fromLTRB(24, 8, 24, 4),
                                            child: Stack(
                                              children: [
                                                for (var i = 0; i < onboardingScenes.length; i++)
                                                  _Pane(
                                                    scene: onboardingScenes[i],
                                                    active: copyIn && i == _page,
                                                    above: i < _page,
                                                    reduce: _reduce,
                                                    gap: vh(1.1, 6, 10),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      _Dots(
                                        key: const Key('onboarding_progress'),
                                        page: _page,
                                        count: onboardingScenes.length,
                                        reduce: _reduce,
                                        onSelect: _go,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.fromLTRB(22, math.max(0, vh(1.2, 6, 10) - 10), 22, vh(2.6, 16, 22) + pad.bottom),
                                        child: GoldActionButton(
                                          key: Key(_isLast ? 'onboarding_get_started' : 'onboarding_next'),
                                          label: _isLast ? 'Get Started' : 'Next',
                                          textStyle: AppTypography.onboardingAction.copyWith(color: AppColors.navy900),
                                          arrow: !_isLast,
                                          nudge: true,
                                          height: vh(6.4, 50, 56),
                                          loading: _finishing,
                                          onPressed: _finishing || controlsIn < 1 ? null : _next,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (handingOff) _HandOff(time: s, screen: screen, stage: stageRect),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── The hand-off from the film ─────────────────────────────────────────────

/// The film's last frame, leaving: the name and motto drop away, and the seal
/// turns as it flies onto the ID card's place for it.
class _HandOff extends StatelessWidget {
  const _HandOff({required this.time, required this.screen, required this.stage});

  final double time;
  final Size screen;

  /// Where the picture's stage sits on the screen.
  final Rect stage;

  /// When the seal lands on the card.
  static const landsAt = .82;

  @override
  Widget build(BuildContext context) {
    final scale = OpeningStage.scaleFor(screen);
    final origin = OpeningStage.originFor(screen);
    // The card's seal on the screen, then on the film's stage.
    final k = OnboardingStageGeometry.scaleIn(stage.size);
    final onScreen = stage.topLeft + OnboardingStageGeometry.originIn(stage.size) + OnboardingStageGeometry.sealOnBox() * k;
    final target = (onScreen - origin) / scale;
    final targetRadius = OnboardingStageGeometry.sealOnCardRadius * OnboardingStageGeometry.cardScale * k / scale;

    final p = easeInOutCubic(seg(time, .1, .8));
    final centre = Offset.lerp(OpeningStage.sealCentre, target, p)! - Offset(30 * math.sin(math.pi * p), 0);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: StageCover(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (time < .3)
                OpeningNameplate(
                  name: OpeningFilm.title,
                  motto: OpeningFilm.tagline,
                  title: 1,
                  mottoIn: 1,
                  leave: seg(time, 0, .3),
                ),
              if (time < landsAt)
                OpeningSeal(
                  centre: centre,
                  radius: lerpD(OpeningStage.sealRadius, targetRadius, p),
                  // A tilt there and back, never edge-on: a coin turned
                  // through 90 degrees would vanish mid-flight.
                  turn: 1.05 * math.sin(math.pi * p),
                  ring: 1 - seg(time, 0, .5),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── The picture ────────────────────────────────────────────────────────────

/// The three pages' pictures in one place; only the current one shows, and
/// a screen reader hears its description once.
class _Stage extends StatelessWidget {
  const _Stage({required this.page, required this.arrival, required this.clock, required this.handOff, required this.reduce});

  final int page;
  final AnimationController arrival;
  final ValueNotifier<double> clock;
  final double handOff;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final fade = Duration(milliseconds: reduce ? 150 : 450);
    final s = handOff;
    // Page one's card swings in as the seal flies to it, then rests,
    // turning a little while motion is allowed.
    final swing = lerpD(1.5, OnboardingStageGeometry.cardRest, easeOutCubic(seg(s, .25, 1.05)));
    return Semantics(
      image: true,
      label: onboardingScenes[page].semanticDescription,
      excludeSemantics: true,
      child: Opacity(
        // Never quite 0, which would skip painting it: the picture is
        // painted, unseen, from the first frame, so its first paint does
        // not land mid-flight.
        opacity: math.max(.004, seg(s, .3, .8)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (var i = 0; i < onboardingScenes.length; i++)
              AnimatedOpacity(
                key: Key('onboarding_picture_$i'),
                opacity: i == page ? 1 : 0,
                duration: fade,
                curve: Curves.ease,
                child: AnimatedBuilder(
                  animation: Listenable.merge([arrival, clock]),
                  builder: (context, _) {
                    final t = clock.value;
                    return OnboardingIllustration(
                      page: i,
                      since: i == page ? arrival.value * _OnboardingScreenState._pageSeconds : _OnboardingScreenState._pageSeconds,
                      time: t,
                      floor: seg(s, .2, .8),
                      cardTurn: swing + .12 * math.sin(t * .9),
                      sealOnCard: s >= _HandOff.landsAt,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── The header ─────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.onSkip});

  /// Null on the final page, which removes Skip from the tree entirely, not
  /// merely fades it. A control at zero opacity is still focusable and still
  /// announced.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox.square(dimension: 36, child: SealBadge()),
        const SizedBox(width: 12),
        // One line (owner, 2026-12-02), capped at 1.5x text; where even
        // that does not fit (a small phone), it shrinks rather than wraps
        // or cuts the name.
        Expanded(
          child: Semantics(
            header: true,
            label: onboardingBrandName,
            excludeSemantics: true,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: wordmarkMaxTextScale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  onboardingBrandLines,
                  maxLines: 1,
                  softWrap: false,
                  style: AppTypography.onboardingBrand.copyWith(color: AppColors.surface),
                ),
              ),
            ),
          ),
        ),
        if (onSkip != null)
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: wordmarkMaxTextScale,
            child: TextButton(
              key: const Key('onboarding_skip'),
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.surface,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              child: Text(tr('Skip'), style: AppTypography.onboardingSkip.copyWith(color: AppColors.surface)),
            ),
          ),
      ],
    );
  }
}

// ── A page's copy ──────────────────────────────────────────────────────────

/// One page's gold line, headline and sentence. All three are laid out in
/// one place, so the panel keeps the height of the tallest and the headline
/// does not jump between pages; only the active one is visible, touchable and
/// announced.
class _Pane extends StatelessWidget {
  const _Pane({required this.scene, required this.active, required this.above, required this.reduce, required this.gap});

  final OnboardingSceneSpec scene;
  final bool active;

  /// A page already passed rises out (up); one ahead waits below.
  final bool above;
  final bool reduce;
  final double gap;

  static const _ease = Cubic(0.2, 0.8, 0.25, 1);

  static final eyebrowStyle = AppTypography.eyebrow.copyWith(color: AppColors.gold500, fontWeight: FontWeight.w700, letterSpacing: 1.4);

  @override
  Widget build(BuildContext context) {
    final duration = Duration(milliseconds: reduce ? 150 : 450);
    final offset = reduce || active ? 0.0 : (above ? -18.0 : 18.0);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(scene.eyebrow.toUpperCase(), style: eyebrowStyle),
        SizedBox(height: gap),
        // Capped at 1.4x: at 2x a 30pt headline on a 320pt phone broke words
        // in half. The sentence below still scales fully.
        MediaQuery.withClampedTextScaling(
          maxScaleFactor: headlineMaxTextScale,
          child: Text.rich(
            TextSpan(
              text: '${scene.headlineLead}\n',
              children: [TextSpan(text: scene.headlineAccent, style: const TextStyle(color: AppColors.gold400))],
            ),
            style: AppTypography.onboardingHeadline.copyWith(color: AppColors.surface),
          ),
        ),
        SizedBox(height: gap),
        Text(scene.subtext, style: AppTypography.onboardingBody.copyWith(color: AppColors.slate300)),
      ],
    );

    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: duration,
          curve: Curves.ease,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: offset),
            duration: duration,
            curve: _ease,
            builder: (context, dy, child) => Transform.translate(offset: Offset(0, dy), child: child),
            child: Semantics(liveRegion: active, child: content),
          ),
        ),
      ),
    );
  }
}

// ── The dots ───────────────────────────────────────────────────────────────

class _Dots extends StatelessWidget {
  const _Dots({super.key, required this.page, required this.count, required this.reduce, required this.onSelect});

  final int page;
  final int count;
  final bool reduce;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final duration = Duration(milliseconds: reduce ? 150 : 350);
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Page ${page + 1} of $count',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            // Each one a 44pt-tall target; the current page's dot is a
            // longer gold pill.
            Semantics(
              button: true,
              selected: i == page,
              label: 'Go to page ${i + 1} of $count',
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: SizedBox(
                  width: i == page ? 34 : 18,
                  height: 44,
                  child: Center(
                    child: AnimatedContainer(
                      duration: duration,
                      curve: const Cubic(0.2, 0.8, 0.25, 1),
                      width: i == page ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == page ? AppColors.gold400 : AppColors.surface.withValues(alpha: .35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
