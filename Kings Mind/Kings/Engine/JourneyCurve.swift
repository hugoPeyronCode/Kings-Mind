//
//  JourneyCurve.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation

/// Difficulty sequencing for the endless Journey, tuned for retention:
///
/// - **Variable-ratio variance** — most levels roll near the base tier with
///   unpredictable relief dips and challenge spikes; unpredictable schedules
///   sustain engagement far better than fixed patterns.
/// - **Milestone bosses** — every 10th level is a guaranteed spike, a peak the
///   player can see coming and chase (goal-gradient), followed by a guaranteed
///   easy breather (effort/release rhythm).
/// - **Slow base ramp** — the center of gravity rises with the ladder so the
///   journey keeps pace with the player.
///
/// Rolls are seeded by the level number, so a given level is the same on
/// every device and replay, yet the sequence reads as random.
/// First draft — a live event system can later reweight these tables.
enum JourneyCurve {
  static func difficulty(forLevel number: Int) -> Difficulty {
    // Onboarding by hand: the first steps must never bite.
    switch number {
    case ..<4: return .easy
    case ..<7: return number.isMultiple(of: 2) ? .medium : .easy
    default: break
    }

    // Milestone boss every 10th level, breather right after it.
    if number.isMultiple(of: 10) { return boss(forLevel: number) }
    if (number - 1).isMultiple(of: 10) { return .easy }

    // The unpredictable middle: relief 18%, core 52%, spike 23%, rare jackpot 7%.
    var rng = SeededRandom(seed: 0x9E37_79B9_7F4A_7C15 &* UInt64(number) &+ 0xD1B5_4A32)
    let roll = Double.random(in: 0..<1, using: &rng)
    let base = baseTier(forLevel: number)
    switch roll {
    case ..<0.18: return base.easier
    case ..<0.70: return base
    case ..<0.93: return base.harder
    default: return base.harder.harder
    }
  }

  /// Where the curve's center of gravity sits as the ladder climbs.
  private static func baseTier(forLevel number: Int) -> Difficulty {
    switch number {
    case ..<12: .easy
    case ..<35: .medium
    default: .hard
    }
  }

  /// Bosses scale with distance into the journey.
  private static func boss(forLevel number: Int) -> Difficulty {
    switch number {
    case ..<30: .hard
    case ..<60: number.isMultiple(of: 20) ? .expert : .hard
    default: .expert
    }
  }
}
