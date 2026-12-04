import 'package:flutter/foundation.dart';

/// One welcome page: a small gold line over a two-line headline, and a
/// promise the app can keep.
///
/// Copy and screen-reader descriptions live here rather than inside widgets,
/// so the words can be reviewed without reading a layout.
@immutable
class OnboardingSceneSpec {
  const OnboardingSceneSpec({
    required this.id,
    required this.eyebrow,
    required this.headline,
    required this.subtext,
    required this.semanticDescription,
  });

  /// Stable id, used for widget keys.
  final String id;

  /// The short gold line over the headline, shown in capitals.
  final String eyebrow;

  /// Two short lines. The break is authored, not left to the layout: these
  /// are the words a citizen reads first and they should break where they were
  /// meant to. The second line is set in gold.
  final String headline;

  /// One sentence of detail. Must not describe anything the app cannot do.
  final String subtext;

  /// What the page's picture shows, for a screen reader.
  final String semanticDescription;

  /// The first headline line (white).
  String get headlineLead => headline.split('\n').first;

  /// The second headline line (gold).
  String get headlineAccent => headline.split('\n').last;
}

/// The three pages, as the owner chose them (2026-12-04: "the app in hand",
/// with the "one city, one app" copy on page one).
///
/// **Copy language.** Filipino headline, English supporting line, the split
/// the app already uses: its home hero greets in Filipino ("Magandang araw")
/// over an English interface.
///
/// Every line is one the app keeps: the resident account and Digital ID,
/// Dokyu and Tulong requests tracked through the canonical statuses, Balita,
/// events, hotlines and evacuation centres, all read live from the server.
/// The pictures' names, numbers and the advisory are samples, and say so.
const onboardingScenes = <OnboardingSceneSpec>[
  OnboardingSceneSpec(
    id: 'scene_lungsod',
    eyebrow: '36 barangay · 1 lungsod',
    headline: 'Isang lungsod,\nisang app.',
    subtext: "Iriga's city services, official news and your resident account, together in one place.",
    semanticDescription:
        "Page 1 of 3: a sample Digital ID card over a map of Iriga, its 36 barangays lit, with Profile, Balita and Services around it",
  ),
  OnboardingSceneSpec(
    id: 'scene_request',
    eyebrow: 'Dokyu at Tulong',
    headline: 'Alam mo kung\nnasaan na.',
    subtext: 'Follow every request from Submitted to Released, with an update at each step.',
    semanticDescription: 'Page 2 of 3: three sample request cards, each showing its status',
  ),
  OnboardingSceneSpec(
    id: 'scene_handa',
    eyebrow: 'Balita at Sakuna',
    headline: 'Una sa balita,\nhanda sa sakuna.',
    subtext: 'Official announcements, events and emergency help from the City, updated live.',
    semanticDescription: 'Page 3 of 3: a sample advisory from the City over the Hotlines and Evacuation cards',
  ),
];

/// Shown beside the seal on every page.
const onboardingBrandName = 'Lungsod ng Iriga';
