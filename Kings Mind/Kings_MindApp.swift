//
//  Kings_MindApp.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI
import SwiftData

@main
struct Kings_MindApp: App {
  private let container: ModelContainer
  @State private var progressStore: ProgressStore
  @State private var audioManager = AudioManager()

  init() {
    let container = try! ModelContainer(for: DailyProgress.self, PlayerProfile.self)
    self.container = container
    _progressStore = State(initialValue: ProgressStore(context: container.mainContext))
  }

  var body: some Scene {
    WindowGroup {
      AppRootView()
        .environment(progressStore)
        .environment(audioManager)
    }
    .modelContainer(container)
  }
}
