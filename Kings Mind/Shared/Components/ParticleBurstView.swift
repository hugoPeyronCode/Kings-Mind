//
//  ParticleBurstView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The win celebration burst: an expanding shockwave ring, a soft flash,
/// then two waves of glowing dots and spinning sparks in theme colors.
/// Pure Canvas + TimelineView with additive blending; everything fades by ~1.8s.
struct ParticleBurstView: View {
  struct Particle {
    let angle: Double
    let speed: Double
    let size: Double
    let lifetime: Double
    let delay: Double
    let colorIndex: Int
    let isSpark: Bool
    let spin: Double
    let twinklePhase: Double

    init(random rng: inout SeededRandom, wave: Int) {
      angle = .random(in: 0..<(2 * .pi), using: &rng)
      speed = .random(in: 70...300, using: &rng) * (wave == 0 ? 1.0 : 0.65)
      size = .random(in: 2...6.5, using: &rng)
      lifetime = .random(in: 0.8...1.6, using: &rng)
      delay = wave == 0 ? 0 : .random(in: 0.12...0.3, using: &rng)
      colorIndex = Int.random(in: 0...2, using: &rng)
      isSpark = Bool.random(using: &rng)
      spin = .random(in: -3...3, using: &rng)
      twinklePhase = .random(in: 0..<(2 * .pi), using: &rng)
    }
  }

  let origin: CGPoint
  let colors: [Color]
  private let particles: [Particle]
  private let startDate = Date()

  init(origin: CGPoint, colors: [Color], particleCount: Int = 70, seed: UInt64 = 0xC0FFEE) {
    self.origin = origin
    self.colors = colors.isEmpty ? [.white] : colors
    var rng = SeededRandom(seed: seed)
    particles = (0..<particleCount).map { Particle(random: &rng, wave: $0 % 2) }
  }

  var body: some View {
    // Cap at 60 fps: on ProMotion the 120 Hz redraw doubled the Canvas cost.
    TimelineView(.animation(minimumInterval: 1 / 60)) { timeline in
      Canvas { context, _ in
        var context = context
        let elapsed = timeline.date.timeIntervalSince(startDate)
        context.blendMode = .plusLighter

        drawFlash(&context, elapsed: elapsed)
        drawShockwave(&context, elapsed: elapsed)

        for particle in particles {
          let life = (elapsed - particle.delay) / particle.lifetime
          guard life >= 0, life < 1 else { continue }

          let eased = 1 - pow(1 - life, 2.2)   // fast launch, gentle settle
          let x = origin.x + cos(particle.angle) * particle.speed * eased
          let y = origin.y + sin(particle.angle) * particle.speed * eased + 50 * life * life
          let twinkle = 0.7 + 0.3 * sin(elapsed * 16 + particle.twinklePhase)
          let fade = (1 - life) * twinkle
          let color = colors[particle.colorIndex % colors.count]
          let radius = particle.size * (1 - 0.35 * life)

          // soft halo on dots only — halving the draw count keeps the burst cheap
          if !particle.isSpark {
            context.opacity = fade * 0.3
            context.fill(
              Path(ellipseIn: CGRect(
                x: x - radius * 2.2, y: y - radius * 2.2,
                width: radius * 4.4, height: radius * 4.4
              )),
              with: .color(color)
            )
          }

          // bright core: a dot, or a spinning spark
          context.opacity = fade
          if particle.isSpark {
            var spark = Path(roundedRect: CGRect(
              x: -radius * 2.4, y: -radius * 0.45,
              width: radius * 4.8, height: radius * 0.9
            ), cornerRadius: radius * 0.45)
            spark = spark
              .applying(CGAffineTransform(rotationAngle: particle.angle + particle.spin * life))
              .applying(CGAffineTransform(translationX: x, y: y))
            context.fill(spark, with: .color(color))
          } else {
            context.fill(
              Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
              with: .color(color)
            )
          }
        }
      }
    }
    .allowsHitTesting(false)
  }

  private func drawShockwave(_ context: inout GraphicsContext, elapsed: Double) {
    let duration = 0.65
    let t = elapsed / duration
    guard t >= 0, t < 1 else { return }
    let eased = 1 - pow(1 - t, 3)
    let radius = 12 + 150 * eased
    context.opacity = (1 - t) * 0.7
    context.stroke(
      Path(ellipseIn: CGRect(
        x: origin.x - radius, y: origin.y - radius,
        width: radius * 2, height: radius * 2
      )),
      with: .color(colors[0]),
      lineWidth: max(0.5, 5 * (1 - t))
    )
  }

  private func drawFlash(_ context: inout GraphicsContext, elapsed: Double) {
    let duration = 0.3
    let t = elapsed / duration
    guard t >= 0, t < 1 else { return }
    let radius = 26 + 40 * t
    context.opacity = (1 - t) * 0.8
    context.fill(
      Path(ellipseIn: CGRect(
        x: origin.x - radius, y: origin.y - radius,
        width: radius * 2, height: radius * 2
      )),
      with: .color(.white)
    )
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    ParticleBurstView(origin: CGPoint(x: 200, y: 350), colors: [.orange, .yellow, .white])
  }
}
