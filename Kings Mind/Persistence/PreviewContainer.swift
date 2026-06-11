//
//  PreviewContainer.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation
import SwiftData

/// In-memory SwiftData container pre-seeded with believable progress,
/// so every #Preview that touches progress works without the real store.
@MainActor
enum PreviewContainer {
  static let shared: ModelContainer = {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(
      for: DailyProgress.self, PlayerProfile.self,
      configurations: config
    )

    let today = DailyProgress(date: .now)
    today.neuronsEarned = 25
    today.levelsCompleted = 3
    today.hintsRemaining = 2
    container.mainContext.insert(today)

    let profile = PlayerProfile()
    profile.totalNeurons = 480
    profile.levelsCompletedAllTime = 57
    profile.journeyLevelsCompleted = 41
    profile.morningLevelsCompleted = 10
    profile.sleepLevelsCompleted = 6
    profile.sharpenLevelsCompleted = 0
    profile.sharpenGrade = 2
    profile.currentStreak = 4
    profile.bestStreak = 9
    container.mainContext.insert(profile)

    return container
  }()

  static var store: ProgressStore {
    ProgressStore(context: shared.mainContext)
  }
}
