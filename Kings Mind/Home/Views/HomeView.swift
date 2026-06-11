//
//  HomeView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Home: daily goal up top, the contextual mode carousel as the hero,
/// and the endless Journey always one tap away at the bottom.
struct HomeView: View {
  let app: AppModel
  let glassNamespace: Namespace.ID

  @Environment(ProgressStore.self) private var store
  @Environment(AudioManager.self) private var audio
  @State private var showSettings = false
  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true

  var body: some View {
    VStack {
      HomeToolbar(glassNamespace: glassNamespace) { showSettings = true }
        .padding(.horizontal)

      DailyGoalBar(mode: .expanded)
        .padding(.horizontal, 28)
        .padding(.top, 10)

      Spacer(minLength: 12)

      ModeCarouselView(app: app) { mood in
        audio.play(.uiTap)
        app.startSession(mood: mood, progress: store)
      }

      Spacer(minLength: 12)

      JourneyButton(levelNumber: store.journeyNextLevelNumber, glassNamespace: glassNamespace) {
        audio.play(.uiTap)
        app.startJourney(progress: store)
      }
      .padding(.bottom, 60)
    }
    .sensoryFeedback(.impact(weight: .medium), trigger: app.scene) { _, new in
      hapticsEnabled && new == .game
    }
    .sheet(isPresented: $showSettings) {
      AppSettingsView(app: app)
        .presentationDetents([.medium, .large])
        .presentationBackground(.thinMaterial)
        .presentationCornerRadius(28)
    }
  }
}

#Preview {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    HomeView(app: AppModel(), glassNamespace: namespace)
  }
  .environment(PreviewContainer.store)
  .environment(AudioManager())
}
