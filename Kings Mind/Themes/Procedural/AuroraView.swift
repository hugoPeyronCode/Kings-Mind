//
//  AuroraView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Flowing animated MeshGradient: northern-lights ribbons of color.
/// Also renders the near-static "minimal" look via a muted palette and tiny drift.
struct AuroraView: View {
  var palette: [Color] = AuroraView.auroraPalette
  var driftSpeed: Double = 0.35
  var driftAmplitude: Double = 0.18
  var minimumFrameInterval: Double = 1 / 30

  @Environment(\.scenePhase) private var scenePhase

  static let auroraPalette: [Color] = [
    Color(red: 0.02, green: 0.05, blue: 0.15),
    Color(red: 0.05, green: 0.25, blue: 0.35),
    Color(red: 0.02, green: 0.08, blue: 0.20),
    Color(red: 0.10, green: 0.45, blue: 0.40),
    Color(red: 0.25, green: 0.60, blue: 0.45),
    Color(red: 0.15, green: 0.25, blue: 0.55),
    Color(red: 0.05, green: 0.10, blue: 0.25),
    Color(red: 0.30, green: 0.30, blue: 0.60),
    Color(red: 0.02, green: 0.04, blue: 0.12),
  ]

  static let minimalPalette: [Color] = [
    Color(white: 0.12), Color(white: 0.18), Color(white: 0.10),
    Color(red: 0.16, green: 0.17, blue: 0.22), Color(white: 0.22), Color(red: 0.12, green: 0.14, blue: 0.18),
    Color(white: 0.08), Color(red: 0.14, green: 0.15, blue: 0.20), Color(white: 0.14),
  ]

  var body: some View {
    TimelineView(.animation(minimumInterval: minimumFrameInterval, paused: scenePhase != .active)) { timeline in
      let t = timeline.date.timeIntervalSinceReferenceDate
      MeshGradient(width: 3, height: 3, points: meshPoints(at: t), colors: palette)
    }
    .ignoresSafeArea()
  }

  /// Corners stay pinned and edge points slide along their edge,
  /// so the mesh always covers the full screen.
  private func meshPoints(at t: TimeInterval) -> [SIMD2<Float>] {
    let s = driftSpeed
    let a = driftAmplitude

    func wave(_ phase: Double, _ scale: Double = 1) -> Float {
      Float(sin(t * s + phase) * a * scale)
    }

    return [
      SIMD2(0, 0),
      SIMD2(0.5 + wave(0.0), 0),
      SIMD2(1, 0),
      SIMD2(0, 0.5 + wave(1.3)),
      SIMD2(0.5 + wave(2.1, 1.4), 0.5 + wave(3.7, 1.2)),
      SIMD2(1, 0.5 + wave(4.2)),
      SIMD2(0, 1),
      SIMD2(0.5 + wave(5.5), 1),
      SIMD2(1, 1),
    ]
  }
}

#Preview("Aurora") {
  AuroraView()
}

#Preview("Minimal") {
  AuroraView(palette: AuroraView.minimalPalette, driftSpeed: 0.08, driftAmplitude: 0.04)
}
