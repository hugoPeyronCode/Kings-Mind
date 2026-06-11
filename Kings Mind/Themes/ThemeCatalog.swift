//
//  ThemeCatalog.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Static registry of every available theme.
enum ThemeCatalog {
  static let mountain = AppTheme(
    id: "mountain",
    name: "Mountain",
    category: .nature,
    background: .image(.background1),
    accent: .orange,
    secondaryAccent: .yellow,
    scrimOpacity: 0.22,
    playlistID: "mountain"
  )

  static let aurora = AppTheme(
    id: "aurora",
    name: "Aurora",
    category: .sky,
    background: .procedural(.aurora),
    accent: .mint,
    secondaryAccent: .teal,
    scrimOpacity: 0.15,
    playlistID: "aurora"
  )

  static let breathe = AppTheme(
    id: "breathe",
    name: "Breathe",
    category: .abstract,
    background: .procedural(.breathingGradient),
    accent: .cyan,
    secondaryAccent: .mint,
    scrimOpacity: 0.15,
    playlistID: "breathe"
  )

  static let nightSky = AppTheme(
    id: "nightSky",
    name: "Night Sky",
    category: .sky,
    background: .procedural(.driftingStars),
    accent: .purple,
    secondaryAccent: .indigo,
    scrimOpacity: 0.15,
    playlistID: "night"
  )

  static let softRain = AppTheme(
    id: "softRain",
    name: "Soft Rain",
    category: .water,
    background: .procedural(.rain),
    accent: .cyan,
    secondaryAccent: .blue,
    scrimOpacity: 0.15,
    playlistID: "rain"
  )

  static let ocean = AppTheme(
    id: "ocean",
    name: "Ocean",
    category: .water,
    background: .procedural(.oceanWaves),
    accent: .teal,
    secondaryAccent: .cyan,
    scrimOpacity: 0.15,
    playlistID: "ocean"
  )

  static let minimal = AppTheme(
    id: "minimal",
    name: "Minimal",
    category: .minimal,
    background: .procedural(.minimalMesh),
    accent: Color(white: 0.92),
    secondaryAccent: .mint,
    scrimOpacity: 0.2,
    playlistID: "minimal"
  )

  // MARK: - Journey worlds
  //
  // ── HOW TO ADD WORLD PHOTOS ────────────────────────────────────────────────
  // Drop an image named  journey_<themeID>  (jpg/png) into Assets.xcassets —
  // e.g. journey_desertDunes, journey_liRiver. Each world renders its
  // procedural fallback until its photo ships. Videos can replace photos later
  // by switching the case to .video(named:fallback:).
  // ───────────────────────────────────────────────────────────────────────────

  static let desertDunes = AppTheme(
    id: "desertDunes",
    name: "Erg Chebbi",
    category: .journey,
    background: .photo(named: "journey_desertDunes", fallback: .breathingGradient),
    accent: .orange,
    secondaryAccent: .yellow,
    scrimOpacity: 0.22,
    playlistID: "minimal"
  )

  static let liRiver = AppTheme(
    id: "liRiver",
    name: "Li River",
    category: .journey,
    background: .photo(named: "journey_liRiver", fallback: .oceanWaves),
    accent: .teal,
    secondaryAccent: .mint,
    scrimOpacity: 0.22,
    playlistID: "ocean"
  )

  static let tuscany = AppTheme(
    id: "tuscany",
    name: "Val d'Orcia",
    category: .journey,
    background: .photo(named: "journey_tuscany", fallback: .minimalMesh),
    accent: .yellow,
    secondaryAccent: .green,
    scrimOpacity: 0.22,
    playlistID: "breathe"
  )

  static let boraBora = AppTheme(
    id: "boraBora",
    name: "Bora Bora",
    category: .journey,
    background: .photo(named: "journey_boraBora", fallback: .oceanWaves),
    accent: .cyan,
    secondaryAccent: .teal,
    scrimOpacity: 0.22,
    playlistID: "ocean"
  )

  static let iceland = AppTheme(
    id: "iceland",
    name: "Highlands",
    category: .journey,
    background: .photo(named: "journey_iceland", fallback: .rain),
    accent: .blue,
    secondaryAccent: .cyan,
    scrimOpacity: 0.22,
    playlistID: "rain"
  )

  static let bamboo = AppTheme(
    id: "bamboo",
    name: "Arashiyama",
    category: .journey,
    background: .photo(named: "journey_bamboo", fallback: .breathingGradient),
    accent: .green,
    secondaryAccent: .mint,
    scrimOpacity: 0.22,
    playlistID: "breathe"
  )

  static let uyuni = AppTheme(
    id: "uyuni",
    name: "Salar de Uyuni",
    category: .journey,
    background: .photo(named: "journey_uyuni", fallback: .driftingStars),
    accent: .cyan,
    secondaryAccent: .indigo,
    scrimOpacity: 0.22,
    playlistID: "night"
  )

  static let antelope = AppTheme(
    id: "antelope",
    name: "Antelope Canyon",
    category: .journey,
    background: .photo(named: "journey_antelope", fallback: .breathingGradient),
    accent: .orange,
    secondaryAccent: .red,
    scrimOpacity: 0.22,
    playlistID: "mountain"
  )

  static let all: [AppTheme] = [
    mountain, aurora, breathe, nightSky, softRain, ocean, minimal,
    desertDunes, liRiver, tuscany, boraBora, iceland, bamboo, uyuni, antelope,
  ]

  static let fallback = mountain

  static func theme(id: String) -> AppTheme {
    all.first { $0.id == id } ?? fallback
  }
}
