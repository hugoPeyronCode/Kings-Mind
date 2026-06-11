//
//  GameToolbar.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

struct GameToolbar: View {
  let difficulty: Difficulty
  let levelNumber: Int
  /// Session length for finite modes ("Level 3 / 10"); nil hides the suffix.
  var totalLevels: Int? = nil
  let hearts: Int
  let glassNamespace: Namespace.ID
  let onBack: () -> Void
  let onSettings: () -> Void

  @Environment(\.appTheme) private var theme

  var body: some View {
    ZStack {
      VStack(spacing: 4) {
        Text(difficulty.displayName)
          .font(.caption2)
          .fontWeight(.black)
          .foregroundStyle(.white.opacity(0.7))
          .padding(.horizontal, 10)
          .padding(.vertical, 4)
          .background(.black.opacity(0.3), in: .capsule)

        HStack(alignment: .firstTextBaseline, spacing: 4) {
          Text("Level \(levelNumber)")
            .font(.title2)
            .fontWeight(.bold)
            .contentTransition(.numericText())

          if let totalLevels {
            Text("/ \(totalLevels)")
              .font(.subheadline)
              .fontWeight(.semibold)
              .opacity(0.55)
          }
        }
        .fontDesign(.rounded)
        .foregroundStyle(.white)
        // Keeps the title legible over bright photo backdrops.
        .shadow(color: .black.opacity(theme.hasPhotoBackground ? 0.55 : 0), radius: 3, y: 1)

        HeartsIndicator(hearts: hearts)
      }

      HStack {
        Button {
          onBack()
        } label: {
          Image(systemName: "chevron.left")
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: .circle)

        Spacer()

        Button {
          onSettings()
        } label: {
          Image(systemName: "gearshape.fill")
            .font(.title3)
            .fontWeight(.bold)
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .glassEffect(.regular, in: .circle)
        .glassEffectID("settingsButton", in: glassNamespace)
      }
    }
    .padding(.horizontal)
  }
}

#Preview {
  @Previewable @Namespace var namespace

  ZStack {
    Color.black.ignoresSafeArea()
    GameToolbar(
      difficulty: .medium,
      levelNumber: 5,
      totalLevels: 10,
      hearts: 2,
      glassNamespace: namespace,
      onBack: {},
      onSettings: {}
    )
  }
}
