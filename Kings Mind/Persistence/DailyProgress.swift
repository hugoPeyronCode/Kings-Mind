//
//  DailyProgress.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation
import SwiftData

/// One row per calendar day: the "brain charge" the player builds by completing
/// levels, plus the daily hint pool (3 fresh hints every day).
@Model
final class DailyProgress {
  @Attribute(.unique) var dayKey: String
  var date: Date
  var neuronsEarned: Int
  var goal: Int
  var levelsCompleted: Int
  var hintsRemaining: Int
  var goalReachedAt: Date?

  init(date: Date, goal: Int = 50, hintsRemaining: Int = 3) {
    self.date = date
    dayKey = Self.dayKey(for: date)
    neuronsEarned = 0
    self.goal = goal
    levelsCompleted = 0
    self.hintsRemaining = hintsRemaining
    goalReachedAt = nil
  }

  static func dayKey(for date: Date) -> String {
    date.formatted(.iso8601.year().month().day())
  }
}
