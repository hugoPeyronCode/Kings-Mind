//
//  GameSettings.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// What a single tap does on an empty cell. Most players note crosses first
/// (the LinkedIn Queens pattern); king-first suits players who rarely mark.
enum TapCycleOrder: String, CaseIterable, Identifiable {
  case markFirst = "✕ first"
  case kingFirst = "King first"

  var id: String { rawValue }
}

enum GameSettingsKey {
  static let haptics = "settings.haptics"
  static let themeID = "settings.themeID"
  static let moodID = "settings.moodID"
  static let musicEnabled = "settings.musicEnabled"
  static let musicVolume = "settings.musicVolume"
  static let sfxEnabled = "settings.sfxEnabled"
  static let sfxVolume = "settings.sfxVolume"
  // Kings
  static let autoX = "kings.autoX"
  static let tapOrder = "kings.tapOrder"
  static let lettersMode = "kings.lettersMode"
  static let tutorialSeen = "kings.tutorialSeen"
}
