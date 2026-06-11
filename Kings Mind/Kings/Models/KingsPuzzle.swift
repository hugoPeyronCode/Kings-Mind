//
//  KingsPuzzle.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// One immutable puzzle: an N×N board cut into N contiguous colored regions,
/// hiding exactly one valid arrangement of N non-touching kings.
/// Generated on-device from a seed — same seed, same puzzle, every device.
nonisolated struct KingsPuzzle: Identifiable, Sendable {
  /// Explicit so a restart can mint a fresh identity for the same board
  /// (SwiftUI `.id` then resets per-level view state).
  let id: UUID
  let number: Int
  let difficulty: Difficulty
  /// Board side N: N rows, N columns, N regions, N kings.
  let size: Int
  /// `regions[row][col]` = region index 0..<N.
  let regions: [[Int]]
  /// `solution[row]` = the column of that row's king.
  let solution: [Int]
  let seed: UInt64
  /// What the solver needed — kept for QA and debug overlays.
  let profile: TacticProfile

  init(
    id: UUID = UUID(),
    number: Int,
    difficulty: Difficulty,
    size: Int,
    regions: [[Int]],
    solution: [Int],
    seed: UInt64,
    profile: TacticProfile = TacticProfile()
  ) {
    self.id = id
    self.number = number
    self.difficulty = difficulty
    self.size = size
    self.regions = regions
    self.solution = solution
    self.seed = seed
    self.profile = profile
  }

  func region(at position: GridPosition) -> Int {
    regions[position.row][position.col]
  }

  /// "A"…"J" for the color-blind letters mode and VoiceOver labels.
  func regionLetter(at position: GridPosition) -> String {
    let scalar = UnicodeScalar(65 + region(at: position)) ?? "A"
    return String(Character(scalar))
  }

  var solutionPositions: [GridPosition] {
    solution.enumerated().map { GridPosition(row: $0.offset, col: $0.element) }
  }

  /// Same board, new identity — used by "restart puzzle".
  func withFreshID() -> KingsPuzzle {
    KingsPuzzle(
      number: number, difficulty: difficulty, size: size,
      regions: regions, solution: solution, seed: seed, profile: profile
    )
  }

  static let sample = KingsGenerator.generate(number: 5, difficulty: .easy, seed: 42)
}
