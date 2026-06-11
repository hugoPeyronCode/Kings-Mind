//
//  MoodCatalog.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The three mode cards of Kings: each decides what you play, see, and hear.
/// (Journey lives outside the catalog — it is the persistent bottom button.)
enum MoodCatalog {
  static let morningBoost = Mood(
    id: "morningBoost",
    name: "Morning Boost",
    tagline: "Ten levels from gentle to sharp — wake your brain up.",
    icon: "sunrise.fill",
    tint: .yellow,
    defaultThemeID: "mountain",
    mode: .morningBoost
  )

  static let sleep = Mood(
    id: "sleep",
    name: "Sleep",
    tagline: "Gentle endless puzzles and soft words to quiet the mind.",
    icon: "moon.zzz.fill",
    tint: .indigo,
    defaultThemeID: "nightSky",
    mode: .sleep
  )

  static let sharpen = Mood(
    id: "sharpen",
    name: "Sharpen Mind",
    tagline: "A short session that finds your edge and ends on a win.",
    icon: "brain.head.profile",
    tint: .orange,
    defaultThemeID: "minimal",
    mode: .sharpen
  )

  static let all: [Mood] = [morningBoost, sleep, sharpen]

  static let fallback = sharpen

  static func mood(id: String) -> Mood {
    all.first { $0.id == id } ?? fallback
  }

  /// Card order for the home carousel: the first card matches the moment —
  /// the wake-up ramp in the morning, the focus session through the day,
  /// the wind-down in the evening and night.
  static func contextualOrder(at date: Date = .now) -> [Mood] {
    let hour = Calendar.current.component(.hour, from: date)
    switch hour {
    case 5..<11:
      return [morningBoost, sharpen, sleep]
    case 11..<18:
      return [sharpen, morningBoost, sleep]
    case 18..<22:
      return [sleep, sharpen, morningBoost]
    default:
      return [sleep, sharpen, morningBoost]
    }
  }
}
