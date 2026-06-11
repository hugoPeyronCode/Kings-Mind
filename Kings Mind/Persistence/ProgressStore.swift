//
//  ProgressStore.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation
import SwiftData

/// Main-actor service over the SwiftData context: daily progress, hints, streaks.
@MainActor
@Observable
final class ProgressStore {
  struct AwardResult {
    let neurons: Int
    let goalJustReached: Bool
  }

  private(set) var today: DailyProgress
  private(set) var profile: PlayerProfile

  private let context: ModelContext

  init(context: ModelContext) {
    self.context = context
    profile = Self.fetchOrCreateProfile(in: context)
    today = Self.fetchOrCreateToday(in: context)

    // One-time backfill: the old shared ladder becomes the Journey ladder.
    if profile.journeyLevelsCompleted == 0, profile.levelsCompletedAllTime > 0 {
      profile.journeyLevelsCompleted = profile.levelsCompletedAllTime
      try? context.save()
    }
  }

  var dailyProgressFraction: Double {
    today.goal > 0 ? min(1, Double(today.neuronsEarned) / Double(today.goal)) : 0
  }

  var isGoalReached: Bool {
    today.neuronsEarned >= today.goal
  }

  /// The Journey level the player resumes next — the only persistent ladder.
  var journeyNextLevelNumber: Int {
    profile.journeyLevelsCompleted + 1
  }

  // MARK: - Mutations

  func awardLevelCompletion(_ difficulty: Difficulty, mode: SessionMode) -> AwardResult {
    refreshDayIfNeeded()
    let neurons = difficulty.neuronReward
    let wasReached = isGoalReached

    today.neuronsEarned += neurons
    today.levelsCompleted += 1
    profile.totalNeurons += neurons
    profile.levelsCompletedAllTime += 1

    switch mode {
    case .journey: profile.journeyLevelsCompleted += 1
    case .morningBoost: profile.morningLevelsCompleted += 1
    case .sleep: profile.sleepLevelsCompleted += 1
    case .sharpen: profile.sharpenLevelsCompleted += 1
    }

    let goalJustReached = !wasReached && isGoalReached
    if goalJustReached {
      today.goalReachedAt = .now
      updateStreak()
    }
    try? context.save()
    return AwardResult(neurons: neurons, goalJustReached: goalJustReached)
  }

  /// Sharpen's adaptive starting strength, adjusted at the end of a session.
  func updateSharpenGrade(_ grade: Int) {
    profile.sharpenGrade = min(max(grade, 1), 6)
    try? context.save()
  }

  func spendHints(_ cost: Int) -> Bool {
    refreshDayIfNeeded()
    guard today.hintsRemaining >= cost else { return false }
    today.hintsRemaining -= cost
    try? context.save()
    return true
  }

  /// Re-points `today` after a midnight rollover (called when the app becomes active).
  func refreshDayIfNeeded() {
    guard DailyProgress.dayKey(for: .now) != today.dayKey else { return }
    today = Self.fetchOrCreateToday(in: context)
  }

  // MARK: - Fetch-or-create

  private static func fetchOrCreateToday(in context: ModelContext) -> DailyProgress {
    let key = DailyProgress.dayKey(for: .now)
    let descriptor = FetchDescriptor<DailyProgress>(predicate: #Predicate { $0.dayKey == key })
    if let existing = try? context.fetch(descriptor).first {
      return existing
    }
    let fresh = DailyProgress(date: .now)
    context.insert(fresh)
    try? context.save()
    return fresh
  }

  private static func fetchOrCreateProfile(in context: ModelContext) -> PlayerProfile {
    if let existing = try? context.fetch(FetchDescriptor<PlayerProfile>()).first {
      return existing
    }
    let fresh = PlayerProfile()
    context.insert(fresh)
    try? context.save()
    return fresh
  }

  private func updateStreak() {
    let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now)
      .map(DailyProgress.dayKey(for:))
    profile.currentStreak = profile.lastGoalDay == yesterday ? profile.currentStreak + 1 : 1
    profile.bestStreak = max(profile.bestStreak, profile.currentStreak)
    profile.lastGoalDay = today.dayKey
  }
}
