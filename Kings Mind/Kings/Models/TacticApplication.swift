//
//  TacticApplication.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// One concrete deduction, ready to show or apply: where to look, what it
/// eliminates, and what it places. The solver logs one per step, the hint
/// overlay plays them as guided mini-lessons, and the tutorial scripts them.
nonisolated struct TacticApplication: Equatable, Sendable {
  enum FocusKind: Equatable, Sendable {
    case region(Int)
    case row(Int)
    case column(Int)
    case cells
    /// A player's own wrong ✕ is blocking every tactic — point at it.
    case badMark
  }

  /// Nil for `.badMark` payloads and freeform tutorial steps.
  let tactic: Tactic?
  /// The "look here" cells, spotlighted in step 1.
  let focusCells: [GridPosition]
  let focusKind: FocusKind
  /// Crosses this deduction produces (ghost ✕ in step 2).
  let eliminations: [GridPosition]
  /// A king this deduction places (T0 / T2), else nil.
  let placement: GridPosition?
  /// One line for the spotlight step ("Look at the purple region…").
  let lookText: String
  /// One line for the deduction step ("…so cross out the rest of the row.").
  let deduceText: String
}
