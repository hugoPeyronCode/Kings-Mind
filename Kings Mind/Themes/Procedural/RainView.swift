//
//  RainView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Soft rain streaks over a dusky gradient.
struct RainView: View {
  struct Drop {
    let x: Double
    let speed: Double
    let length: Double
    let phase: Double
    let opacity: Double

    init(random rng: inout SeededRandom) {
      x = .random(in: 0...1, using: &rng)
      speed = .random(in: 0.25...0.6, using: &rng)
      length = .random(in: 0.04...0.10, using: &rng)
      phase = .random(in: 0...1, using: &rng)
      opacity = .random(in: 0.15...0.45, using: &rng)
    }
  }

  var minimumFrameInterval: Double = 1 / 30

  @Environment(\.scenePhase) private var scenePhase

  private let drops: [Drop] = {
    var rng = SeededRandom(seed: 0x12A19)
    return (0..<60).map { _ in Drop(random: &rng) }
  }()

  var body: some View {
    ZStack {
      LinearGradient(
        colors: [
          Color(red: 0.10, green: 0.13, blue: 0.20),
          Color(red: 0.06, green: 0.09, blue: 0.15),
          Color(red: 0.04, green: 0.06, blue: 0.11),
        ],
        startPoint: .top,
        endPoint: .bottom
      )

      TimelineView(.animation(minimumInterval: minimumFrameInterval, paused: scenePhase != .active)) { timeline in
        let t = timeline.date.timeIntervalSinceReferenceDate

        Canvas { context, size in
          for drop in drops {
            let progress = (t * drop.speed + drop.phase).truncatingRemainder(dividingBy: 1)
            let topY = progress * (1 + drop.length) - drop.length
            let x = drop.x * size.width + 6 * progress   // slight slant
            var path = Path()
            path.move(to: CGPoint(x: x, y: topY * size.height))
            path.addLine(to: CGPoint(x: x + 2, y: (topY + drop.length) * size.height))
            context.stroke(
              path,
              with: .color(.white.opacity(drop.opacity)),
              style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
            )
          }
        }
      }
    }
    .ignoresSafeArea()
  }
}

#Preview {
  RainView()
}
