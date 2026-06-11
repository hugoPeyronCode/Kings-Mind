//
//  KingsGridView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// The board: flush cells (regions must read as contiguous shapes), the
/// border lattice, one drag gesture feeding the view model's stroke machine,
/// and the win burst. All input logic lives in the view model — the grid
/// only converts points to cells.
struct KingsGridView: View {
  let viewModel: KingsViewModel
  let cellSize: CGFloat
  var showsLetters = false

  @Environment(\.appTheme) private var theme
  @State private var dragHasBegun = false

  var body: some View {
    VStack(spacing: 0) {
      ForEach(0..<viewModel.puzzle.size, id: \.self) { row in
        HStack(spacing: 0) {
          ForEach(0..<viewModel.puzzle.size, id: \.self) { col in
            let position = GridPosition(row: row, col: col)
            KingsCellView(
              state: viewModel.cellState(at: position),
              size: cellSize,
              row: row,
              col: col,
              regionIndex: viewModel.puzzle.region(at: position),
              regionLetter: viewModel.puzzle.regionLetter(at: position),
              showsLetter: showsLetters,
              isShaking: viewModel.shakingCell == position,
              isSwept: isSwept(position),
              isCrowning: viewModel.winPhase == .crown && viewModel.lastPlacedKing == position
            )
            .contentShape(Rectangle())
          }
        }
      }
    }
    .overlay {
      RegionBordersOverlay(regions: viewModel.puzzle.regions, cellSize: cellSize)
    }
    .clipShape(.rect(cornerRadius: 14, style: .continuous))
    .coordinateSpace(name: "grid")
    .gesture(dragGesture)
    .overlay(alignment: .topLeading) {
      burstOverlay
    }
  }

  // MARK: - Gesture handling

  private var dragGesture: some Gesture {
    DragGesture(minimumDistance: 0, coordinateSpace: .named("grid"))
      .onChanged { value in
        let isFirstSample = !dragHasBegun
        dragHasBegun = true
        guard let position = cellPosition(at: value.location) else { return }
        viewModel.strokeSample(at: position, isFirst: isFirstSample)
      }
      .onEnded { _ in
        dragHasBegun = false
        viewModel.strokeEnded()
      }
  }

  private func cellPosition(at point: CGPoint) -> GridPosition? {
    guard point.x >= 0, point.y >= 0 else { return nil }
    let col = Int(point.x / cellSize)
    let row = Int(point.y / cellSize)
    guard row < viewModel.puzzle.size, col < viewModel.puzzle.size else { return nil }
    return GridPosition(row: row, col: col)
  }

  // MARK: - Win choreography

  private func isSwept(_ position: GridPosition) -> Bool {
    guard viewModel.winPhase == .cascade || viewModel.winPhase == .bloom else { return false }
    return viewModel.cascadeOrder(ofRegion: viewModel.puzzle.region(at: position)) < viewModel.cascadeCount
  }

  // MARK: - Particle burst

  @ViewBuilder
  private var burstOverlay: some View {
    if viewModel.winPhase == .burst || viewModel.winPhase == .done,
       let origin = viewModel.lastPlacedKing {
      let margin: CGFloat = 140
      let board = CGFloat(viewModel.puzzle.size) * cellSize
      let center = CGPoint(
        x: CGFloat(origin.col) * cellSize + cellSize / 2 + margin,
        y: CGFloat(origin.row) * cellSize + cellSize / 2 + margin
      )

      ParticleBurstView(
        origin: center,
        colors: [theme.accent, theme.secondaryAccent, .white]
      )
      .frame(width: board + margin * 2, height: board + margin * 2)
      .offset(x: -margin, y: -margin)
      .allowsHitTesting(false)
    }
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    KingsGridView(viewModel: KingsViewModel(), cellSize: 56, showsLetters: true)
  }
}
