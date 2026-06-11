//
//  DailyGoalBar.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The "brain charge" bar: fills as levels are completed during the day.
/// Expanded on the home screen, compact above the game.
struct DailyGoalBar: View {
  enum Mode {
    case expanded
    case compact
  }

  let mode: Mode

  @Environment(ProgressStore.self) private var store
  @Environment(\.appTheme) private var theme
  @Environment(AudioManager.self) private var audio
  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true

  var body: some View {
    bar
      .sensoryFeedback(.success, trigger: store.isGoalReached) { _, reached in
        hapticsEnabled && reached
      }
      .onChange(of: store.isGoalReached) { _, reached in
        if reached { audio.play(.goalReached) }
      }
      .animation(Motion.calm, value: store.dailyProgressFraction)
  }

  @ViewBuilder
  private var bar: some View {
    switch mode {
    case .expanded:
      HStack(spacing: 12) {
        Image(systemName: "brain.fill")
          .font(.headline)
          .foregroundStyle(theme.accent)

        track(height: 10)

        Text("\(store.today.neuronsEarned)/\(store.today.goal)")
          .font(.subheadline)
          .fontWeight(.bold)
          .fontDesign(.rounded)
          .foregroundStyle(.white)
          .contentTransition(.numericText(value: Double(store.today.neuronsEarned)))

        if store.profile.currentStreak > 0 {
          streakBadge
        }
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 10)
      .glassEffect(theme.chromeGlass, in: .capsule)

    case .compact:
      HStack(spacing: 8) {
        Image(systemName: "brain.fill")
          .font(.caption)
          .foregroundStyle(theme.accent)

        track(height: 6)
          .frame(width: 64)

        Text("\(store.today.neuronsEarned)")
          .font(.caption)
          .fontWeight(.bold)
          .fontDesign(.rounded)
          .foregroundStyle(.white)
          .contentTransition(.numericText(value: Double(store.today.neuronsEarned)))
      }
      .padding(.horizontal, 12)
      .padding(.vertical, 6)
      .glassEffect(theme.chromeGlass, in: .capsule)
    }
  }

  private var streakBadge: some View {
    HStack(spacing: 2) {
      Image(systemName: "flame.fill")
      Text("\(store.profile.currentStreak)")
        .contentTransition(.numericText())
    }
    .font(.caption)
    .fontWeight(.black)
    .foregroundStyle(theme.secondaryAccent)
  }

  private func track(height: CGFloat) -> some View {
    GeometryReader { proxy in
      ZStack(alignment: .leading) {
        Capsule()
          .fill(.white.opacity(0.15))

        Capsule()
          .fill(LinearGradient(
            colors: [theme.accent, theme.secondaryAccent],
            startPoint: .leading,
            endPoint: .trailing
          ))
          .frame(width: max(height, proxy.size.width * store.dailyProgressFraction))
          .shadow(color: store.isGoalReached ? theme.accent.opacity(0.7) : .clear, radius: 4)
          .phaseAnimator(store.isGoalReached ? [1.0, 0.8] : [1.0]) { view, opacity in
            view.opacity(opacity)
          } animation: { _ in .easeInOut(duration: 1.5) }
      }
    }
    .frame(height: height)
  }
}

#Preview("Expanded") {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    DailyGoalBar(mode: .expanded)
      .padding(.horizontal)
  }
  .environment(PreviewContainer.store)
  .environment(AudioManager())
}

#Preview("Compact") {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    DailyGoalBar(mode: .compact)
  }
  .environment(PreviewContainer.store)
  .environment(AudioManager())
}
