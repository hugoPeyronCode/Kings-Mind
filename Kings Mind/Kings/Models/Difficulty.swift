//
//  Difficulty.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

enum Difficulty: String, CaseIterable, Codable, Identifiable {
  case easy
  case medium
  case hard
  case expert

  var id: String { rawValue }

  var displayName: String {
    switch self {
    case .easy: "EASY"
    case .medium: "MEDIUM"
    case .hard: "HARD"
    case .expert: "EXPERT"
    }
  }

  /// Difficulty is a tactic profile, not just a size: what scales is the
  /// number of free openings and how deep the cross-chains go.
  var config: KingsGenerationConfig {
    switch self {
    case .easy:
      // A couple of free kings to start, then pure counting with a taste of T3.
      KingsGenerationConfig(
        size: 6, loneRegions: 2...3, minRegionSize: 1,
        profile: ProfileTarget(
          t0: 2...3, t3Floor: 1, t4Floor: 0, t5Floor: 0,
          t4Ceiling: 0, t5Ceiling: 0, openers: []
        )
      )
    case .medium:
      // One free king; the signature T3 chains carry the solve.
      KingsGenerationConfig(
        size: 8, loneRegions: 1...1, minRegionSize: 1,
        profile: ProfileTarget(
          t0: 1...1, t3Floor: 2, t4Floor: 0, t5Floor: 0,
          t4Ceiling: 0, t5Ceiling: 0, openers: []
        )
      )
    case .hard:
      // No free start — the first move is a cross the player must find.
      KingsGenerationConfig(
        size: 9, loneRegions: 0...0, minRegionSize: 2,
        profile: ProfileTarget(
          t0: 0...0, t3Floor: 2, t4Floor: 1, t5Floor: 0,
          t4Ceiling: Int.max, t5Ceiling: 1,
          openers: [.t3LineBoundRegion, .t4Suffocation]
        )
      )
    case .expert:
      KingsGenerationConfig(
        size: 10, loneRegions: 0...0, minRegionSize: 2,
        profile: ProfileTarget(
          t0: 0...0, t3Floor: 2, t4Floor: 1, t5Floor: 1,
          t4Ceiling: Int.max, t5Ceiling: 3,
          openers: [.t3LineBoundRegion, .t4Suffocation]
        )
      )
    }
  }

  var neuronReward: Int {
    switch self {
    case .easy: 5
    case .medium: 10
    case .hard: 15
    case .expert: 25
    }
  }

  // MARK: - Tier arithmetic (allCases is ordered easy → expert)

  var tierIndex: Int { Self.allCases.firstIndex(of: self) ?? 0 }

  /// One notch gentler, clamped at easy.
  var easier: Difficulty { Self.allCases[max(0, tierIndex - 1)] }

  /// One notch tougher, clamped at expert.
  var harder: Difficulty { Self.allCases[min(Self.allCases.count - 1, tierIndex + 1)] }
}
