//
//  LevelBanner.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The reusable glass bandeau: introduces a level before play,
/// congratulates the player after the win animation, and carries the
/// Sleep mode wind-down interludes.
/// Shares `glassEffectID("primaryAction")` with the home Journey button,
/// so the pill morphs into the first banner when a session starts.
struct LevelBanner: View {
  enum Style: Equatable {
    case intro(levelNumber: Int, difficulty: Difficulty, worldName: String?)
    case victory(message: String, neuronsEarned: Int)
    case interlude(text: String)
    /// Out of hearts: refill (for daily hints) or restart the puzzle free.
    case failed
  }

  let style: Style
  let glassNamespace: Namespace.ID
  var onTap: (() -> Void)? = nil
  var refillDisabled: Bool = false
  var onRefill: (() -> Void)? = nil
  var onRestart: (() -> Void)? = nil

  @Environment(\.appTheme) private var theme
  @State private var displayedNeurons = 0

  var body: some View {
    content
      .padding(.vertical, 20)
      .frame(maxWidth: .infinity)
      .glassEffect(.regular.tint(theme.accent.opacity(0.25)), in: .rect(cornerRadius: 32, style: .continuous))
      .glassEffectID("primaryAction", in: glassNamespace)
      .padding(.horizontal, 24)
      .contentShape(.rect(cornerRadius: 32, style: .continuous))
      .onTapGesture { onTap?() }
  }

  @ViewBuilder
  private var content: some View {
    switch style {
    case .intro(let levelNumber, let difficulty, let worldName):
      VStack(spacing: 8) {
        if let worldName {
          Text(worldName.uppercased())
            .font(.caption2)
            .fontWeight(.black)
            .tracking(2)
            .foregroundStyle(theme.secondaryAccent)
        }

        Text(difficulty.displayName)
          .font(.caption)
          .fontWeight(.black)
          .foregroundStyle(.white.opacity(0.75))
          .padding(.horizontal, 12)
          .padding(.vertical, 4)
          .background(.black.opacity(0.3), in: .capsule)

        Text("Level \(levelNumber)")
          .font(.largeTitle)
          .fontWeight(.bold)
          .fontDesign(.rounded)
          .foregroundStyle(.white)
          .contentTransition(.numericText())
      }

    case .victory(let message, let neuronsEarned):
      VStack(spacing: 8) {
        Text(message)
          .font(.title)
          .fontWeight(.bold)
          .fontDesign(.rounded)
          .foregroundStyle(.white)

        HStack(spacing: 6) {
          Image(systemName: "brain.fill")
          Text("+\(displayedNeurons)")
            .contentTransition(.numericText(value: Double(displayedNeurons)))
        }
        .font(.title3)
        .fontWeight(.bold)
        .fontDesign(.rounded)
        .foregroundStyle(theme.secondaryAccent)

        Text("Tap to continue")
          .font(.caption)
          .foregroundStyle(.white.opacity(0.55))
      }
      .onAppear {
        displayedNeurons = 0
        withAnimation(.smooth(duration: 0.9).delay(0.35)) {
          displayedNeurons = neuronsEarned
        }
      }

    case .interlude(let text):
      VStack(spacing: 12) {
        Image(systemName: "moon.stars.fill")
          .font(.title2)
          .foregroundStyle(theme.secondaryAccent.opacity(0.9))
          .symbolEffect(.breathe.plain, options: .repeating)

        Text(text)
          .font(.title3)
          .fontWeight(.medium)
          .fontDesign(.rounded)
          .foregroundStyle(.white.opacity(0.92))
          .multilineTextAlignment(.center)
          .lineSpacing(4)
          .padding(.horizontal, 28)

        Text("Tap to continue")
          .font(.caption)
          .foregroundStyle(.white.opacity(0.45))
      }

    case .failed:
      VStack(spacing: 12) {
        Image(systemName: "heart.slash.fill")
          .font(.title2)
          .foregroundStyle(.white.opacity(0.85))

        Text("Out of hearts")
          .font(.title)
          .fontWeight(.bold)
          .fontDesign(.rounded)
          .foregroundStyle(.white)

        Text("Every wrong king left a truthful ✕ behind.")
          .font(.footnote)
          .foregroundStyle(.white.opacity(0.6))

        HStack(spacing: 12) {
          bannerButton(
            title: "Refill hearts",
            caption: refillDisabled ? "needs 2 hints" : "2 hints",
            icon: "heart.fill",
            disabled: refillDisabled
          ) {
            onRefill?()
          }

          bannerButton(
            title: "Restart",
            caption: "free",
            icon: "arrow.counterclockwise",
            disabled: false
          ) {
            onRestart?()
          }
        }
        .padding(.top, 4)
      }
    }
  }

  private func bannerButton(
    title: String,
    caption: String,
    icon: String,
    disabled: Bool,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      VStack(spacing: 2) {
        HStack(spacing: 6) {
          Image(systemName: icon)
            .font(.subheadline)
          Text(title)
            .font(.subheadline)
            .fontWeight(.bold)
        }
        Text(caption)
          .font(.caption2)
          .opacity(0.65)
      }
      .fontDesign(.rounded)
      .foregroundStyle(.white)
      .padding(.horizontal, 18)
      .padding(.vertical, 10)
    }
    .buttonStyle(.plain)
    .glassEffect(.regular.tint(.black.opacity(0.25)), in: .capsule)
    .disabled(disabled)
    .opacity(disabled ? 0.45 : 1)
  }
}

#Preview("Intro") {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    LevelBanner(
      style: .intro(levelNumber: 12, difficulty: .hard, worldName: "The Dolomites"),
      glassNamespace: namespace
    )
  }
}

#Preview("Victory") {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    LevelBanner(
      style: .victory(message: CalmCopy.victories[0], neuronsEarned: 15),
      glassNamespace: namespace
    )
  }
}

#Preview("Interlude") {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.nightSky)
    LevelBanner(
      style: .interlude(text: "Still here? Lovely. One more slow puzzle, then maybe rest."),
      glassNamespace: namespace
    )
  }
}

#Preview("Failed") {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    LevelBanner(
      style: .failed,
      glassNamespace: namespace,
      onRefill: {},
      onRestart: {}
    )
  }
}
