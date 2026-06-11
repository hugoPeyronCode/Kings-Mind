//
//  AppTheme.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

enum ThemeCategory: String, CaseIterable, Identifiable {
  case nature = "Nature"
  case sky = "Sky"
  case water = "Water"
  case abstract = "Abstract"
  case minimal = "Minimal"
  case journey = "Journey"

  var id: String { rawValue }
}

/// Code-generated animated backgrounds — no asset files required.
enum ProceduralBackground: String {
  case aurora
  case breathingGradient
  case driftingStars
  case rain
  case oceanWaves
  case minimalMesh
}

enum ThemeBackground {
  case image(ImageResource)
  case procedural(ProceduralBackground)
  /// Looked up by name at runtime: drop `<name>.jpg/png` into the asset
  /// catalog and it appears; renders `fallback` until the photo ships.
  case photo(named: String, fallback: ProceduralBackground)
  /// Data-ready for looping video backgrounds; renders `fallback` until video files ship.
  case video(named: String, fallback: ProceduralBackground)
}

struct AppTheme: Identifiable, Equatable {
  let id: String
  let name: String
  let category: ThemeCategory
  let background: ThemeBackground
  let accent: Color
  let secondaryAccent: Color
  /// Dark scrim over the background; keep ≥ 0.15 so white text stays legible on bright themes.
  let scrimOpacity: Double
  /// Music playlist this theme suggests (see AudioCatalog for the file-naming convention).
  let playlistID: String?

  /// Photo and video backdrops are busier and brighter than procedural ones,
  /// so tiles and overlays add extra contrast on top of the scrim.
  var hasPhotoBackground: Bool {
    switch background {
    case .image, .photo, .video: true
    case .procedural: false
    }
  }

  /// Glass for chrome (toolbars, pills, buttons) that must stay readable on
  /// any backdrop: clear over calm procedural scenes, dark-tinted over photos.
  var chromeGlass: Glass {
    hasPhotoBackground ? .regular.tint(.black.opacity(0.28)) : .clear
  }

  static func == (lhs: AppTheme, rhs: AppTheme) -> Bool { lhs.id == rhs.id }
}
