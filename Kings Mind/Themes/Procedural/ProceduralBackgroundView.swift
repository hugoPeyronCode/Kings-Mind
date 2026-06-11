//
//  ProceduralBackgroundView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Dispatches a `ProceduralBackground` kind to its animated view.
/// `minimumFrameInterval` lets preview cards run the same scenes at a lower frame rate.
struct ProceduralBackgroundView: View {
  let kind: ProceduralBackground
  var minimumFrameInterval: Double = 1 / 30

  var body: some View {
    switch kind {
    case .aurora:
      AuroraView(minimumFrameInterval: minimumFrameInterval)
    case .breathingGradient:
      BreathingGradientView(minimumFrameInterval: minimumFrameInterval)
    case .driftingStars:
      DriftingStarsView(minimumFrameInterval: minimumFrameInterval)
    case .rain:
      RainView(minimumFrameInterval: minimumFrameInterval)
    case .oceanWaves:
      OceanWavesView(minimumFrameInterval: minimumFrameInterval)
    case .minimalMesh:
      AuroraView(
        palette: AuroraView.minimalPalette,
        driftSpeed: 0.08,
        driftAmplitude: 0.04,
        minimumFrameInterval: minimumFrameInterval
      )
    }
  }
}

#Preview {
  ProceduralBackgroundView(kind: .aurora)
}
