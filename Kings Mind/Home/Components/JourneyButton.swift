//
//  JourneyButton.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The persistent main mode, always one tap away at the bottom of home:
/// endless levels continuing the player's lifetime progression.
/// Shares `glassEffectID("primaryAction")` with the level banner,
/// so the pill morphs into the first intro banner when a run starts.
struct JourneyButton: View {
  let levelNumber: Int
  let glassNamespace: Namespace.ID
  let action: () -> Void

  @Environment(\.appTheme) private var theme

  var body: some View {
    Button(action: action) {
      HStack(spacing: 12) {
        Image(systemName: "infinity")
          .font(.title2)
          .fontWeight(.bold)

        VStack(alignment: .leading, spacing: 1) {
          Text("JOURNEY")
            .font(.title3)
            .fontWeight(.bold)

          Text("Level \(levelNumber) · \(JourneyAtlas.world(forLevel: levelNumber).name)")
            .font(.caption)
            .fontWeight(.semibold)
            .opacity(0.7)
            .contentTransition(.numericText())
        }

        Spacer()

        Image(systemName: "chevron.right")
          .font(.headline)
          .fontWeight(.bold)
          .opacity(0.7)
      }
      .fontDesign(.rounded)
      .foregroundStyle(.white)
      .padding(.horizontal, 28)
      .frame(width: 300, height: 70)
      .contentShape(.rect(cornerRadius: 32, style: .continuous))
    }
    .buttonStyle(.plain)
    .glassEffect(theme.chromeGlass, in: .rect(cornerRadius: 32, style: .continuous))
    .glassEffectID("primaryAction", in: glassNamespace)
  }
}

#Preview {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    JourneyButton(levelNumber: 12, glassNamespace: namespace) {}
  }
}
