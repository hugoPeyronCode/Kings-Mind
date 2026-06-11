//
//  TacticSolver.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// The pure-logic solver: applies tactics T0–T5 in rank order, one step at
/// a time, until the board is solved or nothing applies. No guessing, ever —
/// a board this loop can't finish is exactly a board the game must reject.
///
/// Every step is logged as a ready-to-show TacticApplication, so the
/// difficulty grading, the guided hints, and the tutorial all share one
/// code path.
nonisolated enum TacticSolver {
  enum CellStatus: Equatable, Sendable {
    case open
    case eliminated
    case king
  }

  /// The solver's working board. Built from a bare layout for generation,
  /// or from the player's truthful state (kings, red crosses, auto ✕)
  /// for hints.
  nonisolated struct Board: Sendable {
    let size: Int
    let regions: [[Int]]
    /// Cells of each region, fixed by the layout.
    let regionCells: [[GridPosition]]
    private(set) var status: [CellStatus]
    private(set) var rowHasKing: [Bool]
    private(set) var colHasKing: [Bool]
    private(set) var regionHasKing: [Bool]
    private(set) var kingsPlaced = 0

    init(size: Int, regions: [[Int]]) {
      self.size = size
      self.regions = regions
      var cells = Array(repeating: [GridPosition](), count: size)
      for row in 0..<size {
        for col in 0..<size {
          cells[regions[row][col]].append(GridPosition(row: row, col: col))
        }
      }
      regionCells = cells
      status = Array(repeating: .open, count: size * size)
      rowHasKing = Array(repeating: false, count: size)
      colHasKing = Array(repeating: false, count: size)
      regionHasKing = Array(repeating: false, count: size)
    }

    /// A board mid-game: the player's kings are always correct (wrong ones
    /// become red crosses), so replaying them keeps the state sound.
    init(size: Int, regions: [[Int]], kings: some Sequence<GridPosition>, eliminated: some Sequence<GridPosition>) {
      self.init(size: size, regions: regions)
      for king in kings { placeKing(at: king) }
      eliminate(eliminated.filter { self.status(at: $0) == .open })
    }

    func status(at position: GridPosition) -> CellStatus {
      status[position.row * size + position.col]
    }

    func freeCells(inRegion region: Int) -> [GridPosition] {
      regionCells[region].filter { status(at: $0) == .open }
    }

    func freeCells(inRow row: Int) -> [GridPosition] {
      (0..<size).map { GridPosition(row: row, col: $0) }.filter { status(at: $0) == .open }
    }

    func freeCells(inColumn col: Int) -> [GridPosition] {
      (0..<size).map { GridPosition(row: $0, col: col) }.filter { status(at: $0) == .open }
    }

    /// Everything a king at `position` would cross out, as the board stands.
    func shadowEliminations(forKingAt position: GridPosition) -> [GridPosition] {
      var shadow: Set<GridPosition> = []
      for col in 0..<size { shadow.insert(GridPosition(row: position.row, col: col)) }
      for row in 0..<size { shadow.insert(GridPosition(row: row, col: position.col)) }
      shadow.formUnion(regionCells[regions[position.row][position.col]])
      for neighbor in position.allNeighbors where neighbor.isInside(size: size) {
        shadow.insert(neighbor)
      }
      shadow.remove(position)
      return shadow.filter { status(at: $0) == .open }.sorted {
        ($0.row, $0.col) < ($1.row, $1.col)
      }
    }

    mutating func placeKing(at position: GridPosition) {
      let eliminations = shadowEliminations(forKingAt: position)
      status[position.row * size + position.col] = .king
      rowHasKing[position.row] = true
      colHasKing[position.col] = true
      regionHasKing[regions[position.row][position.col]] = true
      kingsPlaced += 1
      eliminate(eliminations)
    }

    mutating func eliminate(_ cells: [GridPosition]) {
      for cell in cells where status(at: cell) == .open {
        status[cell.row * size + cell.col] = .eliminated
      }
    }
  }

  struct Step: Sendable {
    let application: TacticApplication
  }

  enum Outcome: Sendable {
    case solved(log: [Step])
    case stuck(log: [Step])

    var log: [Step] {
      switch self {
      case .solved(let log), .stuck(let log): log
      }
    }
  }

  // MARK: - Full solve (generation gate + grading input)

  static func solve(size: Int, regions: [[Int]]) -> Outcome {
    var board = Board(size: size, regions: regions)
    var log: [Step] = []
    while board.kingsPlaced < size {
      guard let step = nextStep(board: board) else {
        return .stuck(log: log)
      }
      apply(step, to: &board)
      log.append(step)
    }
    return .solved(log: log)
  }

  static func apply(_ step: Step, to board: inout Board) {
    if let placement = step.application.placement {
      board.placeKing(at: placement)
    } else {
      board.eliminate(step.application.eliminations)
    }
  }

  /// The solver's log distilled into the difficulty grade.
  static func profile(of log: [Step]) -> TacticProfile {
    var profile = TacticProfile()
    profile.opener = log.first?.application.tactic
    for step in log {
      if let tactic = step.application.tactic {
        profile.counts[tactic, default: 0] += 1
      }
    }
    return profile
  }

  // MARK: - One deduction (shared by solve, hints, and the tutorial)

  /// The lowest-ranked tactic that applies right now, or nil if the board
  /// needs guessing (generation rejects) or is complete.
  static func nextStep(board: Board) -> Step? {
    if let step = findLoneRegion(board) { return step }
    if let step = findLastCell(board) { return step }
    if let step = findLineBoundRegion(board) { return step }
    if let step = findSuffocation(board) { return step }
    if let step = findClaimedLines(board) { return step }
    return nil
  }

  // MARK: T0 — lone tile

  private static func findLoneRegion(_ board: Board) -> Step? {
    for region in 0..<board.size where !board.regionHasKing[region] {
      guard board.regionCells[region].count == 1,
            let cell = board.regionCells[region].first,
            board.status(at: cell) == .open
      else { continue }
      let name = RegionPalette.name(forRegion: region)
      return Step(application: TacticApplication(
        tactic: .t0LoneRegion,
        focusCells: [cell],
        focusKind: .region(region),
        eliminations: board.shadowEliminations(forKingAt: cell),
        placement: cell,
        lookText: "The \(name) region is a single square.",
        deduceText: "Its king can only go here."
      ))
    }
    return nil
  }

  // MARK: T2 — last cell standing

  private static func findLastCell(_ board: Board) -> Step? {
    for row in 0..<board.size where !board.rowHasKing[row] {
      let free = board.freeCells(inRow: row)
      if free.count == 1, let cell = free.first {
        return lastCellStep(board, cell: cell, focus: .row(row),
                            place: "Only one free square is left in this row.")
      }
    }
    for col in 0..<board.size where !board.colHasKing[col] {
      let free = board.freeCells(inColumn: col)
      if free.count == 1, let cell = free.first {
        return lastCellStep(board, cell: cell, focus: .column(col),
                            place: "Only one free square is left in this column.")
      }
    }
    for region in 0..<board.size where !board.regionHasKing[region] {
      let free = board.freeCells(inRegion: region)
      if free.count == 1, let cell = free.first {
        let name = RegionPalette.name(forRegion: region)
        return lastCellStep(board, cell: cell, focus: .region(region),
                            place: "The \(name) region has one free square left.")
      }
    }
    return nil
  }

  private static func lastCellStep(
    _ board: Board, cell: GridPosition, focus: TacticApplication.FocusKind, place: String
  ) -> Step {
    let focusCells: [GridPosition] = switch focus {
    case .row(let row): (0..<board.size).map { GridPosition(row: row, col: $0) }
    case .column(let col): (0..<board.size).map { GridPosition(row: $0, col: col) }
    case .region(let region): board.regionCells[region]
    case .cells, .badMark: [cell]
    }
    return Step(application: TacticApplication(
      tactic: .t2LastCell,
      focusCells: focusCells,
      focusKind: focus,
      eliminations: board.shadowEliminations(forKingAt: cell),
      placement: cell,
      lookText: place,
      deduceText: "The king has to go there."
    ))
  }

  // MARK: T3 — line-bound region (the signature tactic)

  private static func findLineBoundRegion(_ board: Board) -> Step? {
    for region in 0..<board.size where !board.regionHasKing[region] {
      let free = board.freeCells(inRegion: region)
      guard free.count >= 2 else { continue }
      let name = RegionPalette.name(forRegion: region)

      let rows = Set(free.map(\.row))
      if rows.count == 1, let row = rows.first {
        let eliminations = board.freeCells(inRow: row)
          .filter { board.regions[$0.row][$0.col] != region }
        if !eliminations.isEmpty {
          return Step(application: TacticApplication(
            tactic: .t3LineBoundRegion,
            focusCells: free,
            focusKind: .region(region),
            eliminations: eliminations,
            placement: nil,
            lookText: "All free squares of the \(name) region sit on one row.",
            deduceText: "That row's king is \(name) — cross out the rest of the row."
          ))
        }
      }

      let cols = Set(free.map(\.col))
      if cols.count == 1, let col = cols.first {
        let eliminations = board.freeCells(inColumn: col)
          .filter { board.regions[$0.row][$0.col] != region }
        if !eliminations.isEmpty {
          return Step(application: TacticApplication(
            tactic: .t3LineBoundRegion,
            focusCells: free,
            focusKind: .region(region),
            eliminations: eliminations,
            placement: nil,
            lookText: "All free squares of the \(name) region sit on one column.",
            deduceText: "That column's king is \(name) — cross out the rest of it."
          ))
        }
      }
    }
    return nil
  }

  // MARK: T4 — suffocation

  private static func findSuffocation(_ board: Board) -> Step? {
    for row in 0..<board.size {
      for col in 0..<board.size {
        let cell = GridPosition(row: row, col: col)
        guard board.status(at: cell) == .open else { continue }
        let shadow = Set(board.shadowEliminations(forKingAt: cell))
        let cellRegion = board.regions[row][col]

        for region in 0..<board.size
        where region != cellRegion && !board.regionHasKing[region] {
          let free = board.freeCells(inRegion: region)
          guard !free.isEmpty, free.allSatisfy({ shadow.contains($0) }) else { continue }
          let name = RegionPalette.name(forRegion: region)
          return Step(application: TacticApplication(
            tactic: .t4Suffocation,
            focusCells: [cell] + free,
            focusKind: .cells,
            eliminations: [cell],
            placement: nil,
            lookText: "Look at this square and the \(name) region.",
            deduceText: "A king here would smother \(name) — cross it out."
          ))
        }
      }
    }
    return nil
  }

  // MARK: T5 — claimed lines

  private static func findClaimedLines(_ board: Board) -> Step? {
    let candidates = (0..<board.size).filter {
      !board.regionHasKing[$0] && !board.freeCells(inRegion: $0).isEmpty
    }
    for k in 2...3 {
      if let step = claimedLines(board, candidates: candidates, k: k, byRows: true) { return step }
      if let step = claimedLines(board, candidates: candidates, k: k, byRows: false) { return step }
    }
    return nil
  }

  private static func claimedLines(_ board: Board, candidates: [Int], k: Int, byRows: Bool) -> Step? {
    guard candidates.count >= k else { return nil }

    func check(_ subset: [Int]) -> Step? {
      let free = subset.flatMap { board.freeCells(inRegion: $0) }
      let lines = Set(free.map { byRows ? $0.row : $0.col })
      guard lines.count == k else { return nil }

      let subsetSet = Set(subset)
      var eliminations: [GridPosition] = []
      for line in lines {
        let lineCells = byRows ? board.freeCells(inRow: line) : board.freeCells(inColumn: line)
        eliminations += lineCells.filter { !subsetSet.contains(board.regions[$0.row][$0.col]) }
      }
      guard !eliminations.isEmpty else { return nil }

      let word = byRows ? "rows" : "columns"
      return Step(application: TacticApplication(
        tactic: .t5ClaimedLines,
        focusCells: free,
        focusKind: .cells,
        eliminations: eliminations,
        placement: nil,
        lookText: "These \(k) regions fit inside the same \(k) \(word).",
        deduceText: "Those \(word) are theirs — cross out everyone else's squares."
      ))
    }

    let n = candidates.count
    if k == 2 {
      for i in 0..<n {
        for j in (i + 1)..<n {
          if let step = check([candidates[i], candidates[j]]) { return step }
        }
      }
    } else {
      for i in 0..<n {
        for j in (i + 1)..<n {
          for l in (j + 1)..<n {
            if let step = check([candidates[i], candidates[j], candidates[l]]) { return step }
          }
        }
      }
    }
    return nil
  }
}
