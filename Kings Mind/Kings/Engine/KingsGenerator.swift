//
//  KingsGenerator.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// Builds puzzles from a seed: place a non-attacking kings permutation,
/// grow regions around it, then keep only boards with exactly one solution
/// that pure tactics (T0–T5) can reach, graded into the tier's profile.
nonisolated enum KingsGenerator {
  static func generate(
    number: Int,
    difficulty: Difficulty,
    seed: UInt64 = UInt64.random(in: .min ... .max)
  ) -> KingsPuzzle {
    // PHASE 1 STUB — deterministic placeholder board so the app shell can be
    // exercised end-to-end. Replaced by the real pipeline in Phase 2
    // (kings permutation → region growth → uniqueness → tactic grading).
    let size = difficulty.config.size
    return KingsPuzzle(
      number: number,
      difficulty: difficulty,
      size: size,
      regions: stripeRegions(size: size),
      solution: splitSolution(size: size),
      seed: seed
    )
  }

  /// Rows as regions: trivially contiguous, one king per region.
  private static func stripeRegions(size: Int) -> [[Int]] {
    (0..<size).map { row in Array(repeating: row, count: size) }
  }

  /// Evens-then-odds columns: one per row/column, never king-adjacent.
  private static func splitSolution(size: Int) -> [Int] {
    let half = (size + 1) / 2
    return (0..<size).map { row in
      row < half ? 2 * row : 2 * (row - half) + 1
    }
  }
}
