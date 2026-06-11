//
//  CellState.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// What one cell shows. Derived per cell by the view model from its
/// underlying truth (kings, manual marks, auto marks, wrong crosses) —
/// precedence: king > wrong cross > manual mark > auto mark > empty.
nonisolated enum CellDisplayState: Equatable, Sendable {
  case empty
  /// A ✕ note: "no king here". `auto` is true when the mark exists only
  /// because a placed king shadows this cell (slightly lighter rendering).
  case marked(auto: Bool)
  case king
  /// The permanent red ✕ left by a wrong king: truthful information,
  /// never erasable, never undoable, inert to taps.
  case wrongCross

  var isMarked: Bool {
    if case .marked = self { return true }
    return false
  }
}
