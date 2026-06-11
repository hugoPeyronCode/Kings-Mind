//
//  OceanWavesView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Three layered sine waves rolling slowly over a deep-sea gradient.
struct OceanWavesView: View {
  var minimumFrameInterval: Double = 1 / 30

  @Environment(\.scenePhase) private var scenePhase

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [
          Color(red: 0.05, green: 0.15, blue: 0.25),
          Color(red: 0.02, green: 0.10, blue: 0.20),
          Color(red: 0.01, green: 0.05, blue: 0.12),
        ],
        startPoint: .top,
        endPoint: .bottom
      )

      TimelineView(.animation(minimumInterval: minimumFrameInterval, paused: scenePhase != .active)) { timeline in
        let t = timeline.date.timeIntervalSinceReferenceDate

        ZStack {
          WaveShape(phase: t * 0.5, amplitude: 14, baseline: 0.62, wavelength: 320)
            .fill(Color(red: 0.10, green: 0.35, blue: 0.45).opacity(0.45))

          WaveShape(phase: t * 0.8 + 2.1, amplitude: 18, baseline: 0.70, wavelength: 240)
            .fill(Color(red: 0.08, green: 0.28, blue: 0.40).opacity(0.55))

          WaveShape(phase: t * 1.1 + 4.4, amplitude: 22, baseline: 0.78, wavelength: 200)
            .fill(Color(red: 0.05, green: 0.20, blue: 0.32).opacity(0.7))
        }
      }
    }
    .ignoresSafeArea()
  }
}

private struct WaveShape: Shape {
  let phase: Double
  let amplitude: Double
  /// Wave midline as a fraction of the view height.
  let baseline: Double
  let wavelength: Double

  func path(in rect: CGRect) -> Path {
    var path = Path()
    let midline = rect.height * baseline
    path.move(to: CGPoint(x: 0, y: midline + sin(phase) * amplitude))
    for x in stride(from: 0.0, through: rect.width, by: 4) {
      let y = midline + sin(x / wavelength * 2 * .pi + phase) * amplitude
      path.addLine(to: CGPoint(x: x, y: y))
    }
    path.addLine(to: CGPoint(x: rect.width, y: rect.height))
    path.addLine(to: CGPoint(x: 0, y: rect.height))
    path.closeSubpath()
    return path
  }
}

#Preview {
  OceanWavesView()
}
