//
//  KingsGenerationConfig.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// Everything the generator needs for one difficulty tier: board size,
/// the opening it must offer (lone-tile regions), and the tactic window
/// the finished puzzle has to grade into.
nonisolated struct KingsGenerationConfig: Sendable {
  /// Board side N: N rows, N columns, N regions, N kings.
  let size: Int
  /// How many regions stay single cells — the free "obvious starts".
  let loneRegions: ClosedRange<Int>
  /// Every region must reach at least this size (hard tiers forbid lone tiles).
  let minRegionSize: Int
  let profile: ProfileTarget
}
