//
//  PlayerProfile.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation
import SwiftData

/// Singleton row: lifetime totals, the daily-goal streak, and one progression
/// per mode — Journey's ladder must never advance from a Sleep session.
@Model
final class PlayerProfile {
  var totalNeurons: Int
  /// Global stat across every mode (display/analytics only).
  var levelsCompletedAllTime: Int
  var currentStreak: Int
  var bestStreak: Int
  /// dayKey of the last day the goal was reached (streak bookkeeping).
  var lastGoalDay: String?

  // Per-mode progressions (defaults keep SwiftData migration lightweight).
  /// The Journey ladder — drives the persistent "Level N" on home.
  var journeyLevelsCompleted: Int = 0
  var morningLevelsCompleted: Int = 0
  var sleepLevelsCompleted: Int = 0
  var sharpenLevelsCompleted: Int = 0
  /// Adaptive starting strength of Sharpen sessions (1...6, see GameSessionViewModel).
  var sharpenGrade: Int = 1

  init() {
    totalNeurons = 0
    levelsCompletedAllTime = 0
    currentStreak = 0
    bestStreak = 0
    lastGoalDay = nil
    journeyLevelsCompleted = 0
    morningLevelsCompleted = 0
    sleepLevelsCompleted = 0
    sharpenLevelsCompleted = 0
    sharpenGrade = 1
  }
}
