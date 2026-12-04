import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'app_card.dart';
import '../theme/app_typography.dart';
import '../theme/app_spacing.dart';

/// A comfortably-sized, tappable row used for hub/menu-style navigation
/// lists (Profile menu today; any future settings-style list tomorrow).
/// Sized for a real mobile touch target (~64dp) rather than a
/// content-only Row, per IRIGA_MOBILE_WEB_ALIGNMENT.md's "reuse before
/// duplicating" rule.
class MenuListTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const MenuListTile({super.key, required this.icon, required this.label, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.rose600 : AppColors.slate700;
    if (context.dependOnInheritedWidgetOfExactType<_MenuGroupScope>() != null) {
      // A row of a MenuGroup: no card or gap of its own, a plain chevron.
      return InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: danger ? AppColors.rose50 : AppColors.brand50,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(icon, size: 19, color: danger ? AppColors.rose600 : AppColors.brand600),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: AppTextSize.body, fontWeight: FontWeight.w600, color: color),
                  ),
                ),
                if (!danger) const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.slate400),
              ],
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: danger ? AppColors.rose50 : AppColors.brand50,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: danger ? AppColors.rose600 : AppColors.brand600),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: AppTextSize.body, fontWeight: FontWeight.w600, color: color),
              ),
            ),
            if (!danger) const ChevronBubble(),
          ],
        ),
      ),
    );
  }
}

/// The round chevron at the end of a tappable row (2026-10 refresh).
class ChevronBubble extends StatelessWidget {
  const ChevronBubble({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: const BoxDecoration(color: AppColors.slate100, shape: BoxShape.circle),
      child: const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.slate500),
    );
  }
}

/// Related menu rows in one card, divided by hairlines (UI audit,
/// 2026-12-04): a card per row stacked nine cards on Profile, each with its
/// own border, shadow and gap, and the list ran far below the fold.
class MenuGroup extends StatelessWidget {
  final List<Widget> children;

  const MenuGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Material(
            type: MaterialType.transparency,
            child: _MenuGroupScope(
              child: Column(
                children: [
                  for (var i = 0; i < children.length; i++) ...[
                    if (i > 0) const Divider(height: 1, thickness: 1, indent: 68, color: AppColors.slate100),
                    children[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuGroupScope extends InheritedWidget {
  const _MenuGroupScope({required super.child});

  @override
  bool updateShouldNotify(_MenuGroupScope oldWidget) => false;
}
