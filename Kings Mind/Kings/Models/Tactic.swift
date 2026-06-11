//
//  Tactic.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// The deduction ladder, obvious → hard. One shared vocabulary powers the
/// solver, the difficulty grading, and the guided hints. T6 ("what-if"
/// guessing) is deliberately absent: the generator rejects any puzzle
/// that would need it, at every difficulty.
nonisolated enum Tactic: String, CaseIterable, Sendable {
  /// A region that is a single cell — its king is forced. The obvious start.
  case t0LoneRegion
  /// A placed king crosses out its row, column, region, and 8 neighbors.
  /// Not a deduction — the propagation that feeds every other tactic
  /// (mirrored in-game by the Auto-X assist).
  case t1KingShadow
  /// A row, column, or region with exactly one free cell left — king there.
  case t2LastCell
  /// All free cells of a region sit on one line → that line's king lives in
  /// this region → cross the rest of the line. The signature tactic.
  case t3LineBoundRegion
  /// A cell whose shadow would smother every free cell of another region —
  /// a king there starves it, so cross the cell out.
  case t4Suffocation
  /// K regions whose free cells all fit in the same K lines own those lines —
  /// cross out every other region's cells inside them.
  case t5ClaimedLines

  var displayName: String {
    switch self {
    case .t0LoneRegion: "Lone tile"
    case .t1KingShadow: "King's shadow"
    case .t2LastCell: "Last cell standing"
    case .t3LineBoundRegion: "Line-bound region"
    case .t4Suffocation: "Suffocation"
    case .t5ClaimedLines: "Claimed lines"
    }
  }

  /// Rank in the ladder; grading and hint selection prefer lower ranks.
  var rank: Int {
    switch self {
    case .t0LoneRegion: 0
    case .t1KingShadow: 1
    case .t2LastCell: 2
    case .t3LineBoundRegion: 3
    case .t4Suffocation: 4
    case .t5ClaimedLines: 5
    }
  }
}

/// What a solved puzzle demanded, distilled from the solver's step log.
/// This profile IS the difficulty grade.
nonisolated struct TacticProfile: Equatable, Sendable {
  var counts: [Tactic: Int] = [:]
  /// The first deduction that wasn't a free opener (T0) or propagation —
  /// what the player must *find* to get started.
  var opener: Tactic?

  func count(_ tactic: Tactic) -> Int { counts[tactic] ?? 0 }
}

/// The acceptance window for one difficulty tier.
///
/// Floors (minimum tactic counts, opener requirement) are quality goals the
/// generator may relax when a seed is being stubborn. Ceilings are the
/// fairness promise to the player — never relaxed: an easy puzzle never
/// needs suffocation, a hard one never needs more than one claimed-lines step.
nonisolated struct ProfileTarget: Sendable {
  let t0: ClosedRange<Int>
  let t3Floor: Int
  let t4Floor: Int
  let t5Floor: Int
  let t4Ceiling: Int
  let t5Ceiling: Int
  /// When non-empty, the profile's opener must be one of these (strict only).
  let openers: Set<Tactic>

  func matches(_ profile: TacticProfile, strict: Bool) -> Bool {
    // Ceilings and the T0 window are structural — always enforced.
    guard t0.contains(profile.count(.t0LoneRegion)) else { return false }
    guard profile.count(.t4Suffocation) <= t4Ceiling else { return false }
    guard profile.count(.t5ClaimedLines) <= t5Ceiling else { return false }
    guard strict else { return true }

    guard profile.count(.t3LineBoundRegion) >= t3Floor else { return false }
    guard profile.count(.t4Suffocation) >= t4Floor else { return false }
    guard profile.count(.t5ClaimedLines) >= t5Floor else { return false }
    if !openers.isEmpty {
      guard let opener = profile.opener, openers.contains(opener) else { return false }
    }
    return true
  }
}
