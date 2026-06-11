//
//  KingsCountingSolver.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// Counts how many king arrangements a region layout admits — the
/// generator's uniqueness gate. Row-by-row backtracking with bitmask
/// pruning: at N ≤ 10 the three simultaneous constraints (columns,
/// regions, adjacency) collapse the search to a few hundred nodes.
nonisolated enum KingsCountingSolver {
  /// Number of valid solutions, stopping early at `limit`.
  /// Only consecutive rows can hold touching kings, so a single
  /// previous-column check covers the whole adjacency constraint.
  static func countSolutions(size: Int, regions: [[Int]], limit: Int = 2) -> Int {
    var count = 0

    func place(row: Int, usedCols: UInt16, usedRegions: UInt16, prevCol: Int) {
      if count >= limit { return }
      if row == size {
        count += 1
        return
      }
      for col in 0..<size {
        let colBit: UInt16 = 1 << col
        if usedCols & colBit != 0 { continue }
        if prevCol >= 0 && abs(col - prevCol) < 2 { continue }
        let regionBit: UInt16 = 1 << regions[row][col]
        if usedRegions & regionBit != 0 { continue }
        place(row: row + 1, usedCols: usedCols | colBit, usedRegions: usedRegions | regionBit, prevCol: col)
        if count >= limit { return }
      }
    }

    place(row: 0, usedCols: 0, usedRegions: 0, prevCol: -1)
    return count
  }

  /// The one solution if exactly one exists, else nil.
  static func uniqueSolution(size: Int, regions: [[Int]]) -> [Int]? {
    var count = 0
    var current = [Int](repeating: -1, count: size)
    var found: [Int]?

    func place(row: Int, usedCols: UInt16, usedRegions: UInt16, prevCol: Int) {
      if count >= 2 { return }
      if row == size {
        count += 1
        if count == 1 { found = current }
        return
      }
      for col in 0..<size {
        let colBit: UInt16 = 1 << col
        if usedCols & colBit != 0 { continue }
        if prevCol >= 0 && abs(col - prevCol) < 2 { continue }
        let regionBit: UInt16 = 1 << regions[row][col]
        if usedRegions & regionBit != 0 { continue }
        current[row] = col
        place(row: row + 1, usedCols: usedCols | colBit, usedRegions: usedRegions | regionBit, prevCol: col)
        if count >= 2 { return }
      }
    }

    place(row: 0, usedCols: 0, usedRegions: 0, prevCol: -1)
    return count == 1 ? found : nil
  }
}
