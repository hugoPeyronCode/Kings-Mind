//
//  DesignSystem.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The app's motion language: calm and smooth, never bouncy.
enum Motion {
  static let sceneChange: Animation = .smooth(duration: 0.65)
  static let calm: Animation = .smooth(duration: 0.5)
  static let snappy: Animation = .smooth(duration: 0.25)
  static let breathe: Animation = .easeInOut(duration: 3.0).repeatForever(autoreverses: true)
}

/// Timings of the level-win choreography.
enum WinTiming {
  /// The end portal opens and absorbs the orb before the sweep fires.
  static let portalOpen: Double = 0.65
  /// Long enough for the tile-by-tile "ta-da-da-da" to read as a rhythm.
  static let sweepTotal: Double = 1.6
  static let minSweepStep: Double = 0.032
  static let bloom: Double = 0.4
  static let burst: Double = 0.8
  static let victoryAutoAdvance: Double = 2.0
}

/// Calm, meditation-flavored copy.
enum CalmCopy {
  static let victories = ["Beautifully done", "Well played", "Mind at ease", "Lovely"]
  /// Sleep mode keeps wins sleepy — no triumph, just drift.
  static let sleepVictories = ["Softly done", "Gently through", "Drifting…", "Quiet and clear"]
  static let goalReached = "Mind fully charged"
  static let sessionEnd = "See you soon"
}
