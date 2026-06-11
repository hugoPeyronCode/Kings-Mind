//
//  GridPosition.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// A cell coordinate. The engine works in these; views convert to points.
nonisolated struct GridPosition: Hashable, Sendable {
  let row: Int
  let col: Int

  init(row: Int, col: Int) {
    self.row = row
    self.col = col
  }

  /// Kings attack like chess kings: the 8 surrounding cells.
  /// Two kings may never be within Chebyshev distance 1 of each other.
  func isKingAdjacent(to other: GridPosition) -> Bool {
    self != other && abs(row - other.row) <= 1 && abs(col - other.col) <= 1
  }

  /// The 4 cardinal neighbors (used by region growth, which is 4-connected).
  var orthogonalNeighbors: [GridPosition] {
    [
      GridPosition(row: row - 1, col: col),
      GridPosition(row: row + 1, col: col),
      GridPosition(row: row, col: col - 1),
      GridPosition(row: row, col: col + 1),
    ]
  }

  /// All 8 surrounding cells — a king's contact zone.
  var allNeighbors: [GridPosition] {
    var result: [GridPosition] = []
    for dr in -1...1 {
      for dc in -1...1 where dr != 0 || dc != 0 {
        result.append(GridPosition(row: row + dr, col: col + dc))
      }
    }
    return result
  }

  func isInside(size: Int) -> Bool {
    row >= 0 && col >= 0 && row < size && col < size
  }
}
