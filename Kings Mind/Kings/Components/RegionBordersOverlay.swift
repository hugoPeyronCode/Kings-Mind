//
//  RegionBordersOverlay.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// All the board's lines in one Canvas pass: a hairline lattice inside
/// regions, bold strokes wherever two regions meet, and a bold frame around
/// the board. The thick borders are the primary structure signal — region
/// identity must never rely on color alone.
struct RegionBordersOverlay: View {
  let regions: [[Int]]
  let cellSize: CGFloat

  private let boldWidth: CGFloat = 2.5
  private let hairlineWidth: CGFloat = 0.5

  var body: some View {
    Canvas { context, _ in
      let size = regions.count
      let board = CGFloat(size) * cellSize

      var hairlines = Path()
      var bolds = Path()

      // Interior edges: compare each cell with its right and bottom
      // neighbor — one segment per edge, never double-painted.
      for row in 0..<size {
        for col in 0..<size {
          let x = CGFloat(col) * cellSize
          let y = CGFloat(row) * cellSize

          if col < size - 1 {
            let edge = verticalEdge(x: x + cellSize, y: y)
            if regions[row][col] != regions[row][col + 1] {
              bolds.addPath(edge)
            } else {
              hairlines.addPath(edge)
            }
          }

          if row < size - 1 {
            let edge = horizontalEdge(x: x, y: y + cellSize)
            if regions[row][col] != regions[row + 1][col] {
              bolds.addPath(edge)
            } else {
              hairlines.addPath(edge)
            }
          }
        }
      }

      // The outer frame is always bold.
      bolds.addRect(CGRect(x: 0, y: 0, width: board, height: board))

      context.stroke(hairlines, with: .color(.white.opacity(0.14)), lineWidth: hairlineWidth)
      context.stroke(
        bolds,
        with: .color(.white.opacity(0.92)),
        style: StrokeStyle(lineWidth: boldWidth, lineCap: .square)
      )
    }
    .allowsHitTesting(false)
  }

  private func verticalEdge(x: CGFloat, y: CGFloat) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: x, y: y))
    path.addLine(to: CGPoint(x: x, y: y + cellSize))
    return path
  }

  private func horizontalEdge(x: CGFloat, y: CGFloat) -> Path {
    var path = Path()
    path.move(to: CGPoint(x: x, y: y))
    path.addLine(to: CGPoint(x: x + cellSize, y: y))
    return path
  }
}

#Preview {
  let regions = [
    [0, 0, 1, 1, 2, 2],
    [0, 3, 3, 1, 2, 2],
    [0, 3, 1, 1, 4, 2],
    [3, 3, 4, 4, 4, 2],
    [3, 5, 5, 4, 5, 5],
    [3, 5, 5, 5, 5, 5],
  ]
  ZStack {
    Color.black.ignoresSafeArea()
    RegionBordersOverlay(regions: regions, cellSize: 52)
      .frame(width: 52 * 6, height: 52 * 6)
  }
}
