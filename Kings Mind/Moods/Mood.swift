//
//  Mood.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// A mood is a home-screen card: it names a way to play (SessionMode),
/// and applies its own theme (which carries the soundscape).
struct Mood: Identifiable, Equatable {
  let id: String
  let name: String
  let tagline: String
  let icon: String
  let tint: Color
  let defaultThemeID: String
  let mode: SessionMode

  static func == (lhs: Mood, rhs: Mood) -> Bool { lhs.id == rhs.id }
}

// MARK: - Card metadata

extension Mood {
  /// Top-right pill on the mode card.
  var durationLabel: String {
    switch mode {
    case .journey: "ENDLESS"
    case .morningBoost: "≈ 12 MIN"
    case .sleep: "WIND-DOWN"
    case .sharpen: "≈ 10 MIN"
    }
  }

  /// Meta chips on the mode card.
  var metaChips: [String] {
    switch mode {
    case .journey: ["Endless", "Your ladder"]
    case .morningBoost: ["10 levels", "Easy → Hard"]
    case .sleep: ["Endless", "Never hard"]
    case .sharpen: ["8 levels", "Adapts to you"]
    }
  }
}
