//
//  BreathingGradientView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// A radial gradient that expands and contracts on a slow 6-second breath cycle —
/// an invitation to breathe along while playing.
struct BreathingGradientView: View {
  var minimumFrameInterval: Double = 1 / 30

  @Environment(\.scenePhase) private var scenePhase

  private let breathPeriod: Double = 6

  var body: some View {
    TimelineView(.animation(minimumInterval: minimumFrameInterval, paused: scenePhase != .active)) { timeline in
      let t = timeline.date.timeIntervalSinceReferenceDate
      let breath = (sin(t * 2 * .pi / breathPeriod) + 1) / 2   // 0...1, 6s cycle

      ZStack {
        Color(red: 0.04, green: 0.07, blue: 0.16)

        RadialGradient(
          colors: [
            Color(red: 0.15, green: 0.45, blue: 0.50).opacity(0.85),
            Color(red: 0.10, green: 0.20, blue: 0.40).opacity(0.4),
            .clear,
          ],
          center: .center,
          startRadius: 20 + 30 * breath,
          endRadius: 320 + 180 * breath
        )
      }
    }
    .ignoresSafeArea()
  }
}

#Preview {
  BreathingGradientView()
}
