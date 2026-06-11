//
//  SeededRandom.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// SplitMix64 — tiny, fast, deterministic. Same seed ⇒ same puzzle on every device.
nonisolated struct SeededRandom: RandomNumberGenerator {
  private var state: UInt64

  init(seed: UInt64) {
    state = seed
  }

  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
  }

  /// Next seed in a deterministic retry chain.
  static func derive(_ seed: UInt64) -> UInt64 {
    var rng = SeededRandom(seed: seed)
    return rng.next()
  }
}
