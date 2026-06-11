//
//  DriftingStarsView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// A calm night sky: ~80 twinkling stars drifting almost imperceptibly.
struct DriftingStarsView: View {
  struct Star {
    let x: Double
    let y: Double
    let size: Double
    let twinkleSpeed: Double
    let phase: Double
    let drift: Double

    init(random rng: inout SeededRandom) {
      x = .random(in: 0...1, using: &rng)
      y = .random(in: 0...1, using: &rng)
      size = .random(in: 0.8...2.6, using: &rng)
      twinkleSpeed = .random(in: 0.4...1.6, using: &rng)
      phase = .random(in: 0..<(2 * .pi), using: &rng)
      drift = .random(in: 0.002...0.008, using: &rng)
    }
  }

  var minimumFrameInterval: Double = 1 / 30

  @Environment(\.scenePhase) private var scenePhase

  private let stars: [Star] = {
    var rng = SeededRandom(seed: 0x57A125)
    return (0..<80).map { _ in Star(random: &rng) }
  }()

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [
          Color(red: 0.03, green: 0.04, blue: 0.12),
          Color(red: 0.07, green: 0.08, blue: 0.20),
          Color(red: 0.10, green: 0.08, blue: 0.22),
        ],
        startPoint: .top,
        endPoint: .bottom
      )

      TimelineView(.animation(minimumInterval: minimumFrameInterval, paused: scenePhase != .active)) { timeline in
        let t = timeline.date.timeIntervalSinceReferenceDate

        Canvas { context, size in
          for star in stars {
            let x = (star.x + t * star.drift).truncatingRemainder(dividingBy: 1)
            let twinkle = (sin(t * star.twinkleSpeed + star.phase) + 1) / 2
            let rect = CGRect(
              x: x * size.width - star.size / 2,
              y: star.y * size.height - star.size / 2,
              width: star.size,
              height: star.size
            )
            context.opacity = 0.25 + 0.75 * twinkle
            context.fill(Path(ellipseIn: rect), with: .color(.white))
          }
        }
      }
    }
    .ignoresSafeArea()
  }
}

#Preview {
  DriftingStarsView()
}
