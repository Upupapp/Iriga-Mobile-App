import 'package:flutter/material.dart';

/// Iriga City's palette: "Concept A — Navy and ribbon yellow" (owner,
/// 2026-12-04), drawn from the city seal (the blue and red shields and the
/// yellow motto ribbon). The anchors are below; every other step of each scale
/// is derived from its anchor's hue and checked for WCAG AA contrast
/// (test/design_standard_test.dart):
///
/// | Name             | Hex       | Token            | Role                                   |
/// |------------------|-----------|------------------|----------------------------------------|
/// | Iriga Navy       | `#0B2260` | [navy900]        | Primary brand, navigation, headers     |
/// | Seal Blue        | `#1447E6` | [brand500]       | Primary fills, links, active states    |
/// | Sky Tint         | `#E6ECFF` | [brand50]        | Information cards, icon tiles          |
/// | Ribbon Yellow    | `#FFD60A` | [gold500]        | Accent, main action (navy type on it)  |
/// | Hill Green       | `#0F6B32` | [emerald700]     | Success, verified (text on [emerald50])|
/// | Seal Red         | `#C81E2B` | [rose600]        | Emergency, critical, destructive       |
/// | Mist             | `#EEF3FB` | [softWhite]      | Main app background                    |
/// | Ink Muted        | `#55617D` | [inkMuted]       | Secondary text                         |
///
/// Seal Blue carries white text at 6.8:1, so it is both the fill and the
/// anchor. Ribbon Yellow is never text on a light ground: it is a surface for
/// navy type, an underline or a ring.
///
/// The token names (navy/brand/gold/emerald/rose) are kept from the app this
/// one was copied from, so every call site picks up the Iriga palette without
/// changing. Do not invent colours outside this file.
class AppColors {
  AppColors._();

  // Navy — sidebar / hero / dark surfaces. Anchor: Iriga Navy (navy900).
  static const navy950 = Color(0xFF06143D);
  static const navy900 = Color(0xFF0B2260);
  static const navy800 = Color(0xFF10307D);
  static const navy700 = Color(0xFF173C93);
  static const navy600 = Color(0xFF1F4BA8);

  // Brand — primary accent (blue). Anchors: Sky Tint (brand50) and Seal
  // Blue (brand500), which is also the AA-safe fill for white text.
  static const brand50 = Color(0xFFE6ECFF);
  static const brand100 = Color(0xFFCCD9FF);
  static const brand200 = Color(0xFFA3BAFC);
  static const brand300 = Color(0xFF6F91F6);
  static const brand400 = Color(0xFF3E6CEF);
  static const brand500 = Color(0xFF1447E6);
  static const brand600 = Color(0xFF1238B8);
  static const brand700 = Color(0xFF0F2F96);
  static const brand800 = Color(0xFF0D2878);
  static const brand900 = Color(0xFF0C2463);

  // Gold — Ribbon Yellow (gold500), from the motto ribbon on the city seal,
  // used sparingly for accents.
  static const gold50 = Color(0xFFFFFBE6);
  static const gold100 = Color(0xFFFFF4BF);
  static const gold200 = Color(0xFFFFEE9E);
  static const gold300 = Color(0xFFFFE570);
  static const gold400 = Color(0xFFFFDD3D);
  static const gold500 = Color(0xFFFFD60A);
  static const gold600 = Color(0xFF8A6A00);
  static const gold700 = Color(0xFF6B4E00);

  /// Mist — the main app background (the token name is kept from Pilar's
  /// "Soft White").
  static const softWhite = Color(0xFFEEF3FB);

  /// Ink Muted — secondary text. Concept A's grey-blue; 6.1:1 on white and
  /// 5.5:1 on Mist, where Tailwind's slate500 (4.3:1 on Mist) falls short.
  static const inkMuted = Color(0xFF55617D);

  // Slate — neutrals (Tailwind's default slate scale, as used throughout
  // the Web Admin for text/background/border on top of the custom tokens).
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);

  // Status system colors (Tailwind defaults) — must match badge.blade.php's
  // universal status system exactly. Each pair is [tint-bg, solid-dot/text].
  static const blue500 = Color(0xFF3B82F6);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue50 = Color(0xFFEFF6FF);
  static const amber500 = Color(0xFFF59E0B);
  static const amber700 = Color(0xFFB45309);
  static const amber50 = Color(0xFFFFFBEB);
  static const indigo500 = Color(0xFF6366F1);
  static const indigo700 = Color(0xFF4338CA);
  static const indigo50 = Color(0xFFEEF2FF);
  static const purple500 = Color(0xFFA855F7);
  static const purple700 = Color(0xFF7E22CE);
  static const purple50 = Color(0xFFFAF5FF);
  // Tailwind sky-*, which is what the Web Admin's `bg-sky-50 text-sky-700
  // bg-sky-500` classes on the `Resubmitted` badge resolve to. Not a new
  // colour invented here: every status hex in this file is the Tailwind
  // default the shared badge component already uses (orange-500 #F97316,
  // emerald-50 #ECFDF5, purple-50 #FAF5FF ... all verified matching).
  static const sky500 = Color(0xFF0EA5E9);
  static const sky700 = Color(0xFF0369A1);
  static const sky50 = Color(0xFFF0F9FF);
  static const orange500 = Color(0xFFF97316);
  static const orange700 = Color(0xFFC2410C);
  static const orange50 = Color(0xFFFFF7ED);
  // Success green — Hill Green (emerald700, from the hills on the seal) with its tint and brighter step.
  static const emerald500 = Color(0xFF12833A);
  static const emerald700 = Color(0xFF0F6B32);
  static const emerald50 = Color(0xFFDDF3E4);
  // Danger red — Seal Red (rose600) and its tint, lighter and text shades.
  static const rose500 = Color(0xFFDB3A45);
  static const rose600 = Color(0xFFC81E2B);
  static const rose700 = Color(0xFFA3121E);
  static const rose50 = Color(0xFFFFF5F5);
  static const teal500 = Color(0xFF14B8A6);
  static const teal700 = Color(0xFF0F766E);
  static const teal50 = Color(0xFFF0FDFA);
  static const cyan500 = Color(0xFF06B6D4);
  static const cyan700 = Color(0xFF0E7490);
  static const cyan50 = Color(0xFFECFEFF);
  static const green500 = Color(0xFF22C55E);
  static const green700 = Color(0xFF15803D);
  static const green50 = Color(0xFFF0FDF4);

  // Semantic aliases used across the mobile app.
  static const success = emerald500;
  static const warning = amber500;
  static const danger = rose600;
  static const info = brand500;

  /// Tulong's module colour (owner, 2026-12-02): Iriga's Hill Green, in
  /// place of the purple carried over from Esperanza. Dokyu keeps the blues.
  /// Aliases of existing tokens, not new colours.
  static const tulong = emerald700;
  static const tulongBright = emerald500;
  static const tulongSoft = emerald50;

  /// Fully transparent: a surface that lets the backdrop behind it show
  /// (the tab screens over RootShell's glass backdrop).
  static const clear = Color(0x00000000);

  /// Balita photos and videos (2026-10-18): the full-screen viewer's ground,
  /// the scrims over a video's tile and controls, and what is drawn on them.
  static const mediaBackdrop = Color(0xFF000000);
  static const mediaScrim = Color(0x8C000000);
  static const mediaScrimStrong = Color(0xAA000000);
  static const onMedia = Color(0xFFFFFFFF);
  static const onMediaMuted = Color(0x66FFFFFF);
  static const onMediaFaint = Color(0x33FFFFFF);

  static const background = softWhite;
  static const surface = Colors.white;
  static const border = slate100;
  static const textPrimary = navy900;
  static const textBody = slate800;

  /// Secondary text: captions, helper lines, timestamps, metadata.
  ///
  /// Was `slate400`, which is **2.56:1** on white — below WCAG AA's 4.5:1
  /// for text — and was used for ~100 lines of real content. `slate500` is
  /// 4.76:1 on white and 4.55:1 on [background]; the smallest step darker
  /// that passes on both surfaces. See docs/DESIGN_GUIDELINES.md §2.
  static const textMuted = inkMuted;

  /// Placeholders, disabled labels and purely decorative glyphs only —
  /// never information a citizen has to read (2.56:1 on white).
  static const textDisabled = slate400;
}
