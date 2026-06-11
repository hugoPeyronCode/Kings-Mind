//
//  WindDownCopy.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation

/// Wind-down interludes for Sleep mode, grounded in sleep-onset research:
///
/// - **Cognitive shuffle / serial diverse imagining** (Beaudoin, SFU): neutral,
///   varied, low-effort cognition displaces bedtime rumination — the gentle
///   puzzles themselves do this job; the copy keeps it aimless and unhurried.
/// - **Imagery beats counting** (Harvey & Payne 2002): picturing tranquil
///   scenes cut sleep-onset time by ~20 min while rote counting did nothing —
///   so prompts paint scenes rather than instruct.
/// - **Paradoxical intention** (CBT-I): trying to sleep raises arousal.
///   Messages give permission to stay, never pressure to sleep.
/// - **Slow, exhale-weighted breathing** downshifts arousal (parasympathetic).
///
/// Stages escalate gently across the session: settle in → breathe →
/// permission → heavy eyes.
enum WindDownCopy {
  /// Interludes appear after the 2nd and 4th levels, then every 3rd —
  /// frequent enough to pace the night, sparse enough not to nag.
  static func shouldShowInterlude(afterLevelsCompleted count: Int, shown: Int) -> Bool {
    let nextAt = shown < 2 ? (shown + 1) * 2 : 4 + (shown - 1) * 3
    return count >= nextAt
  }

  /// Picks within the stage pool, seeded so a session never repeats itself
  /// in the same order two nights in a row.
  static func message(interludeIndex index: Int, seed: UInt64) -> String {
    let pool = stages[min(index, stages.count - 1)]
    var rng = SeededRandom(seed: seed &+ UInt64(index) &* 0x9E37_79B9)
    let offset = Int.random(in: 0..<pool.count, using: &rng)
    return pool[offset]
  }

  private static let stages: [[String]] = [
    // Settle in — calm imagery, nothing to do.
    [
      "Picture a slow tide smoothing the sand, line after line.",
      "Imagine lanterns drifting down a dark, quiet river.",
      "A meadow at dusk. Grass bending in a slow, warm wind.",
    ],
    // Breathe — exhale longer than inhale.
    [
      "Breathe in for four… and out for six.",
      "Slow your breath. Let your shoulders drop away.",
      "One soft breath per square. No hurry at all.",
    ],
    // Permission — never pressure (trying to sleep keeps you awake).
    [
      "No need to sleep yet. Stay as long as you like.",
      "Still here? Lovely. One more slow puzzle, then maybe rest.",
      "Nothing to finish tonight. You can stop anytime.",
    ],
    // Heavy eyes — the gentle goodbye.
    [
      "Your eyes feel heavy. The stars will keep your place.",
      "Maybe set the phone down after this one. The kings will wait.",
      "Let tonight's last thoughts wander somewhere soft.",
    ],
  ]
}
