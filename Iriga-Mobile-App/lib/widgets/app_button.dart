import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, ghost, danger, gold, navy }

enum AppButtonSize { sm, md, lg }

/// The app's one button. Every screen uses this instead of raw
/// ElevatedButton so styling stays centralized (Section 2 of the alignment
/// doc).
///
/// The 2026-12 design (modern SaaS): flat solid fills, rounded 12, a 1px
/// edge on the light variants and a hairline shadow, settling by 2% and
/// darkening a shade when pressed. No gradient, no clay sheen, no glow.
///
/// - [AppButtonVariant.primary] / [AppButtonVariant.gold]: gold with navy
///   text, the main action. A module accent (Tulong's green) overrides it.
/// - [AppButtonVariant.navy]: navy with white text, the strong secondary.
/// - [AppButtonVariant.secondary]: the outline button — light, navy edge,
///   navy text (Back, Cancel, Upload).
/// - [AppButtonVariant.danger]: red with white text, for destructive acts.
/// - [AppButtonVariant.ghost]: text only.
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool iconTrailing;
  final bool loading;
  final bool fullWidth;

  /// Overrides the primary fill for a module with its own colour (Tulong's
  /// green). Null keeps the standard gold. Must carry white text at AA,
  /// which every module accent does.
  final Color? accent;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.icon,
    this.iconTrailing = false,
    this.loading = false,
    this.fullWidth = false,
    this.accent,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  EdgeInsets get _padding => switch (widget.size) {
    AppButtonSize.sm => const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
    AppButtonSize.md => const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
    AppButtonSize.lg => const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.lg),
  };

  /// Minimum heights from the design standard (AppSizes, web `--size-btn-*`).
  /// Padding plus line height already reaches them today (38/44/51 measured
  /// in widget tests), but that sum depends on the font's metrics; the floor
  /// makes the 44pt touch target a guarantee rather than a coincidence.
  double get _minHeight => switch (widget.size) {
    AppButtonSize.sm => AppSizes.buttonHeightCompact,
    AppButtonSize.md => AppSizes.buttonHeight,
    AppButtonSize.lg => AppSizes.buttonHeightLg,
  };

  double get _fontSize => widget.size == AppButtonSize.lg
      ? AppTextSize.card
      : (widget.size == AppButtonSize.sm ? AppTextSize.helper : AppTextSize.body);

  _VariantStyle get _colors {
    final accent = widget.accent;
    return switch (widget.variant) {
      AppButtonVariant.primary => _VariantStyle(
        fill: accent ?? AppColors.gold400,
        foreground: accent != null ? AppColors.surface : AppColors.navy950,
        border: accent != null ? null : AppColors.gold500,
      ),
      AppButtonVariant.gold => const _VariantStyle(
        fill: AppColors.gold400,
        foreground: AppColors.navy950,
        border: AppColors.gold500,
      ),
      AppButtonVariant.navy => const _VariantStyle(fill: AppColors.navy900, foreground: AppColors.surface),
      AppButtonVariant.secondary => const _VariantStyle(
        fill: AppColors.surface,
        foreground: AppColors.navy900,
        border: AppColors.slate300,
      ),
      AppButtonVariant.ghost => const _VariantStyle(fill: AppColors.clear, foreground: AppColors.slate600, raised: false),
      AppButtonVariant.danger => const _VariantStyle(fill: AppColors.rose600, foreground: AppColors.surface),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final enabled = !widget.loading && widget.onPressed != null;
    final down = _pressed && enabled;
    final radius = BorderRadius.circular(AppRadius.md);

    final label = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading) ...[
          SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: c.foreground)),
          const SizedBox(width: AppSpacing.sm),
        ] else if (widget.icon != null && !widget.iconTrailing) ...[
          Icon(widget.icon, size: widget.size == AppButtonSize.lg ? 18 : 16, color: c.foreground),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: AppTypography.button.copyWith(color: c.foreground, fontSize: _fontSize, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!widget.loading && widget.icon != null && widget.iconTrailing) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(widget.icon, size: widget.size == AppButtonSize.lg ? 18 : 16, color: c.foreground),
        ],
      ],
    );

    // A hairline-tight shadow at rest (Tailwind's shadow-xs); pressed, it
    // goes and the button settles by 2%. Flat: no gradient, no sheen.
    final shadows = <BoxShadow>[
      if (enabled && c.raised && !down)
        BoxShadow(color: AppColors.navy900.withValues(alpha: 0.08), blurRadius: 2, offset: const Offset(0, 1)),
    ];

    // Announced as a button, with its label, as one node.
    //
    // `InkWell` contributes a tap action and nothing else, so until 2026-08-30
    // every AppButton in the app reached a screen reader as a piece of text
    // that happened to be tappable — never as a button, and never with its
    // enabled/disabled state. `MergeSemantics` is what puts the flag and the
    // label on the same node rather than two siblings.
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        // A disabled button looked exactly like an active one, so Resubmit
        // seemed to do nothing when tapped (QA run 2026-10-04). Loading keeps
        // full strength: its spinner already says why.
        child: Opacity(
          opacity: widget.onPressed == null && !widget.loading ? 0.45 : 1,
          child: AnimatedScale(
            scale: down ? 0.98 : 1,
            duration: const Duration(milliseconds: 90),
            curve: Curves.easeOut,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: widget.fullWidth ? double.infinity : null,
              decoration: BoxDecoration(
                borderRadius: radius,
                color: down && c.fill != AppColors.clear ? Color.lerp(c.fill, AppColors.navy950, 0.06) : c.fill,
                border: c.border != null ? Border.all(color: c.border!) : null,
                boxShadow: shadows,
              ),
              child: Material(
                color: AppColors.clear,
                borderRadius: radius,
                child: InkWell(
                  borderRadius: radius,
                  onTap: widget.loading ? null : widget.onPressed,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  child: Padding(
                    padding: _padding,
                    // Row centres its children vertically, so a taller floor
                    // keeps the label centred without changing the width.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: _minHeight - _padding.vertical),
                      child: label,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VariantStyle {
  final Color fill;
  final Color foreground;
  final Color? border;

  /// Sits on the page with a hairline shadow (all but the text-only ghost).
  final bool raised;

  const _VariantStyle({required this.fill, required this.foreground, this.border, this.raised = true});
}
