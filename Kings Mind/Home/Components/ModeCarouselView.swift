//
//  ModeCarouselView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The hero of the home screen: big paging mode cards. Swiping a card into
/// focus retunes the whole environment (background + soundscape); tapping it
/// starts the mode. Card order is contextual — see MoodCatalog.contextualOrder.
struct ModeCarouselView: View {
  let app: AppModel
  let onEnter: (Mood) -> Void

  /// Frozen for this appearance of the home screen, so cards don't reshuffle
  /// mid-browse when the clock crosses a daypart boundary.
  private let moods = MoodCatalog.contextualOrder()

  @State private var focusedMoodID: String?
  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true

  var body: some View {
    ScrollView(.horizontal) {
      HStack(spacing: 18) {
        ForEach(moods) { mood in
          ModeCardView(mood: mood) { onEnter(mood) }
            // Full width of the margin-inset container; the margins (not the
            // frame) create the neighbor peek, so snap geometry stays exact.
            .containerRelativeFrame(.horizontal)
            .scrollTransition { content, phase in
              content
                .scaleEffect(phase.isIdentity ? 1 : 0.92)
                .opacity(phase.isIdentity ? 1 : 0.55)
            }
        }
      }
      .scrollTargetLayout()
    }
    .contentMargins(.horizontal, 44, for: .scrollContent)
    .scrollTargetBehavior(.viewAligned)
    .scrollPosition(id: $focusedMoodID)
    .scrollIndicators(.hidden)
    .sensoryFeedback(.selection, trigger: focusedMoodID) { old, _ in
      hapticsEnabled && old != nil   // silent on the initial programmatic landing
    }
    .onChange(of: focusedMoodID) { _, id in
      guard let id, let mood = moods.first(where: { $0.id == id }) else { return }
      withAnimation(Motion.calm) {
        app.selectMood(mood)
      }
    }
    .task {
      // Land on the contextual card; onChange applies its environment.
      focusedMoodID = moods.first?.id
    }
  }
}

#Preview {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    ModeCarouselView(app: AppModel()) { _ in }
  }
  .environment(AudioManager())
}
