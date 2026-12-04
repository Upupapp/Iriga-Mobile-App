import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'iriga_nav_motion.dart';
import 'nav_item_data.dart';

/// One destination cell in [IrigaCurvedNavBar]'s base row. Direct port
/// of Servana's `ServanaNavItem`: the label is ALWAYS shown (not only for
/// the active tab, which is how Iriga's old floating pill behaved) and
/// occupies a fixed position, so nothing shifts when selection changes. The
/// icon row above it is a reserved, fixed-height box that goes empty while
/// this tab is active — the active icon is shown instead inside the
/// travelling gold capsule, which sits exactly on that row. Icon row and
/// label are centred together, so the space above and below them matches.
class IrigaNavItem extends StatelessWidget {
  final NavItemData item;
  final bool isActive;
  final VoidCallback onTap;

  const IrigaNavItem({super.key, required this.item, required this.isActive, required this.onTap});

  // 2026-12 redesign (modern SaaS): the active tab is a soft brand-tint
  // capsule with a navy filled icon and a navy label; the others are muted
  // ink line icons (6.1:1 on white).
  static const Color _activeColor = AppColors.navy900;
  static const Color _bubbleColor = AppColors.brand50;
  static const Color _inactiveColor = AppColors.textMuted;

  /// The label's line height; [IrigaCurvedNavBar] uses it to place the
  /// capsule on the icon row.
  static const double labelLineHeight = 1.1;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? _activeColor : _inactiveColor;
    return Expanded(
      child: Semantics(
        label: item.label,
        button: true,
        selected: isActive,
        excludeSemantics: true,
        // excludeSemantics drops the InkResponse's tap too: without its own
        // onTap a screen reader's double-tap did nothing (QA 2026-11-18).
        onTap: onTap,
        child: InkResponse(
          onTap: onTap,
          containedInkWell: true,
          highlightShape: BoxShape.rectangle,
          radius: 40,
          child: SizedBox(
            height: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Flexible: at 2x text the label needs a few points, and
                // this reserved icon row gives them up — the 24pt icon
                // still fits.
                Flexible(
                  child: SizedBox(
                    height: IrigaNavMotion.bubbleHeight,
                    child: isActive
                        ? const SizedBox.shrink()
                        : Center(child: Icon(item.outlineIcon, color: color, size: IrigaNavMotion.iconSize)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: IrigaNavMotion.labelGap),
                  child: Text(
                    item.label,
                    maxLines: 1,
                    // The system text scale is deliberately NOT clamped here.
                    // It used to be capped at 1.3x. Measured 2026-08-29 (FE 05)
                    // with the clamp removed, at 280/320/360/412pt:
                    //   - no overflow at any width, at any scale up to 2.0x;
                    //   - the label grows 12pt -> 23pt, which is the whole point
                    //     for a citizen who set large text;
                    //   - "Profile" already ellipsized at 1.3x *with* the clamp,
                    //     so the clamp never bought legibility — it only made
                    //     the same truncated word smaller.
                    // Ellipsis is visual only: the semantics tree still carries
                    // the full label, so a screen reader is unaffected. The icon
                    // above carries the identity regardless.
                    // nav_access_overflow_test.dart holds this at 2.0x.
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.sans,
                      fontSize: AppTextSize.fine,
                      height: labelLineHeight,
                      color: color,
                      letterSpacing: -0.1,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The travelling active marker over whichever slot is selected: a brand-
/// tint capsule inside the bar, around the icon. Once Servana's
/// `_ActiveBubble`, a ball floating above the bar.
class IrigaActiveBubble extends StatelessWidget {
  final NavItemData item;
  final bool reduced;

  const IrigaActiveBubble({super.key, required this.item, required this.reduced});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: IrigaNavMotion.bubbleDiameter,
      height: IrigaNavMotion.bubbleHeight,
      // Flat (2026-12): a soft brand-tint capsule with a hairline edge.
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.full),
        color: IrigaNavItem._bubbleColor,
        border: Border.all(color: AppColors.brand100),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: reduced ? const Duration(milliseconds: 1) : IrigaNavMotion.selection,
          transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
          child: Icon(
            item.filledIcon,
            key: ValueKey(item.label),
            color: IrigaNavItem._activeColor,
            size: IrigaNavMotion.iconSize,
          ),
        ),
      ),
    );
  }
}
