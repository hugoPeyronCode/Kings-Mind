//
//  AppModel.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Root state machine: which scene is visible and which theme is active.
/// Theme and mood ids are bridged to UserDefaults manually because
/// @AppStorage cannot live inside an @Observable type.
@MainActor
@Observable
final class AppModel {
  var scene: AppScene = .home
  private(set) var activeSession: GameSessionViewModel?

  var themeID: String {
    didSet { UserDefaults.standard.set(themeID, forKey: GameSettingsKey.themeID) }
  }

  var moodID: String {
    didSet { UserDefaults.standard.set(moodID, forKey: GameSettingsKey.moodID) }
  }

  var theme: AppTheme { ThemeCatalog.theme(id: themeID) }
  var mood: Mood { MoodCatalog.mood(id: moodID) }

  init() {
    themeID = UserDefaults.standard.string(forKey: GameSettingsKey.themeID) ?? ThemeCatalog.fallback.id
    moodID = UserDefaults.standard.string(forKey: GameSettingsKey.moodID) ?? MoodCatalog.fallback.id
  }

  /// Picking a mood retunes the app: its theme (and that theme's soundscape)
  /// applies immediately. A manual theme pick in settings overrides until the next mood tap.
  func selectMood(_ mood: Mood) {
    moodID = mood.id
    themeID = mood.defaultThemeID
  }

  /// The main mode: endless levels resuming its own persistent ladder.
  /// The Journey travels across real-world places — entering it (and crossing
  /// each world boundary) retunes the environment to the current stop.
  func startJourney(progress: ProgressStore) {
    let session = GameSessionViewModel(mode: .journey, progress: progress)
    themeID = JourneyAtlas.world(forLevel: progress.journeyNextLevelNumber).themeID
    session.onWorldChange = { [weak self] world in
      self?.themeID = world.themeID
    }
    begin(session)
  }

  /// A mode card session: retunes the app to the mood, then runs its mode.
  func startSession(mood: Mood, progress: ProgressStore) {
    selectMood(mood)
    begin(GameSessionViewModel(mode: mood.mode, progress: progress))
  }

  private func begin(_ session: GameSessionViewModel) {
    session.onSessionEnd = { [weak self] in self?.endGame() }
    activeSession = session
    withAnimation(Motion.sceneChange) {
      scene = .game
    }
  }

  func endGame() {
    withAnimation(Motion.sceneChange) {
      scene = .home
    }
    // Keep the session alive until the exit transition has played out.
    Task { [weak self] in
      try? await Task.sleep(for: .seconds(0.7))
      guard let self, scene == .home else { return }
      activeSession = nil
    }
  }
}
