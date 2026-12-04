import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'iriga_nav_motion.dart';

/// The central "+" launcher — direct port of Servana's `ServanaBookAction`.
/// Same press choreography (scale down, overshoot past 1.0, settle) and the
/// same rule for when [onPressed] fires: after the press animation BEGINS
/// (so whatever it opens starts appearing while the button is still
/// settling), guarded by `mounted` so it can never fire for a widget
/// disposed mid-animation.
///
/// [activeIcon]/[activeAccent] are Iriga's own addition to Servana's
/// source: Servana's Book action never renders as selected, because Servana
/// has no in-app destination "beneath" it that stays reachable while its
/// sheet is open. Iriga's "+" launches Dokyu/Tulong, which the citizen
/// can navigate while the launcher's affordance should still read as the
/// current context — so when non-null, this circle swaps from the resting
/// gold "+" to that destination's own icon/color, crossfading exactly like
/// a tab's active bubble (see IrigaActiveBubble) swaps icons, rather
/// than just gaining a ring. Driven by the root shell, not by this widget's
/// own press state.
class IrigaCenterAction extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData? activeIcon;
  final Color? activeAccent;

  const IrigaCenterAction({super.key, required this.onPressed, this.activeIcon, this.activeAccent});

  @override
  State<IrigaCenterAction> createState() => _IrigaCenterActionState();
}

class _IrigaCenterActionState extends State<IrigaCenterAction> {
  double _scale = 1;

  Future<void> _run() async {
    final reduced = IrigaNavMotion.reduced(context);
    if (!reduced) {
      setState(() => _scale = IrigaNavMotion.pressScale);
      await Future<void>.delayed(IrigaNavMotion.press);
      if (!mounted) return;
      setState(() => _scale = IrigaNavMotion.releaseScale);
      await Future<void>.delayed(IrigaNavMotion.pressRelease);
      if (!mounted) return;
      setState(() => _scale = 1);
    }
    if (!mounted) return;
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.activeIcon != null;
    // Navy with a gold plus (2026-10 refresh): the active tab's bubble is
    // gold now, and two gold circles side by side read as one control.
    final fill = widget.activeAccent ?? AppColors.navy900;
    final reduced = IrigaNavMotion.reduced(context);

    return Semantics(
      button: true,
      label: active ? 'Dokyu and Tulong launcher, active' : 'Open Dokyu and Tulong',
      excludeSemantics: true,
      // Its own tap: excludeSemantics drops the GestureDetector's below, so a
      // TalkBack or VoiceOver double-tap reached a button that did nothing.
      onTap: _run,
      child: GestureDetector(
        onTap: _run,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: _scale,
          duration: IrigaNavMotion.press,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: IrigaNavMotion.press,
            width: IrigaNavMotion.centerDiameter,
            height: IrigaNavMotion.centerDiameter,
            // Flat (2026-12): a solid navy disc (or the open module's own
            // colour) in a white ring, lifted by one soft shadow that tightens
            // when pressed.
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: Border.all(color: AppColors.surface, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy900.withValues(alpha: _scale < 1 ? 0.18 : 0.26),
                  blurRadius: _scale < 1 ? 6 : 14,
                  offset: Offset(0, _scale < 1 ? 2 : 6),
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: reduced ? const Duration(milliseconds: 1) : IrigaNavMotion.selection,
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                child: Icon(
                  widget.activeIcon ?? Icons.add_rounded,
                  key: ValueKey(widget.activeIcon ?? Icons.add_rounded),
                  color: widget.activeAccent != null ? AppColors.surface : AppColors.gold400,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
