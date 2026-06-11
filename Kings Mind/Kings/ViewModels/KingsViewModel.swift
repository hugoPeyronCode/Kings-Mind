//
//  KingsViewModel.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// One puzzle of Kings: board truth, the tap/drag input machine, hearts,
/// undo/redo, the timer, and the win choreography.
///
/// Board truth is four sets — kings, manual ✕, auto ✕, permanent red ✕ —
/// and every cell's display state derives from them. Auto marks are always
/// recomputed from the placed kings (never reference-counted), so removing
/// a king can never strand or steal a mark.
@MainActor
@Observable
final class KingsViewModel {
  enum WinPhase: Equatable {
    case none
    case crown    // the final king pulses
    case cascade  // regions shimmer one by one, radiating from the last king
    case bloom    // the whole board swells once
    case burst    // particle burst on the last king, scrim brightens
    case done
  }

  let puzzle: KingsPuzzle

  // Board truth.
  private(set) var kings: Set<GridPosition> = []
  private(set) var manualMarks: Set<GridPosition> = []
  private(set) var autoMarks: Set<GridPosition> = []
  private(set) var wrongCrosses: Set<GridPosition> = []

  // Lives & flow.
  private(set) var hearts = 3
  private(set) var isLocked = false
  private(set) var isComplete = false
  private(set) var winPhase: WinPhase = .none
  private(set) var cascadeCount = 0
  private(set) var lastPlacedKing: GridPosition?
  private(set) var shakingCell: GridPosition?
  private(set) var elapsedSeconds = 0

  /// Mirrors the Auto-X setting; the view syncs it. Marks are maintained
  /// either way so toggling mid-puzzle is consistent.
  var autoXVisible = UserDefaults.standard.object(forKey: GameSettingsKey.autoX) == nil
    ? true
    : UserDefaults.standard.bool(forKey: GameSettingsKey.autoX)

  // Haptic tick counters (views observe via .sensoryFeedback(trigger:)).
  private(set) var placeTick = 0     // king placed — impact rising with fill
  private(set) var markTick = 0      // mark painted / cycled / removed — light
  private(set) var undoTick = 0      // undo / redo — soft
  private(set) var errorTick = 0     // wrong king — .error
  private(set) var warningTick = 0   // inert tap (red cross) — .warning
  private(set) var cascadeTick = 0   // win cascade beats — crescendo
  var interactionTick = 0            // any board change — drives sounds

  var hintCount = 3
  var onWinSequenceFinished: (() -> Void)?
  var onPuzzleFailed: (() -> Void)?
  /// Forwards hint spending to the daily pool (set by the session).
  var onHintsSpent: ((Int) -> Void)?

  private struct Snapshot {
    let kings: Set<GridPosition>
    let manualMarks: Set<GridPosition>
  }

  private var undoStack: [Snapshot] = []
  private var redoStack: [Snapshot] = []
  private var strokeState: StrokeState?
  private var regionCascadeOrder: [Int] = []
  private var winTask: Task<Void, Never>?
  private var shakeTask: Task<Void, Never>?
  private var timerTask: Task<Void, Never>?
  private var isTimerPaused = false

  init(puzzle: KingsPuzzle = .sample) {
    self.puzzle = puzzle
  }

  // MARK: - Derived state

  func cellState(at position: GridPosition) -> CellDisplayState {
    if kings.contains(position) { return .king }
    if wrongCrosses.contains(position) { return .wrongCross }
    if manualMarks.contains(position) { return .marked(auto: false) }
    if autoXVisible && autoMarks.contains(position) { return .marked(auto: true) }
    return .empty
  }

  var kingsRemaining: Int { max(0, puzzle.size - kings.count) }

  /// 0 with no kings, 1 with all of them — drives the haptic crescendo.
  var fillProgress: Double {
    Double(kings.count) / Double(max(puzzle.size, 1))
  }

  var heartsLost: Int { 3 - hearts }

  var canUndo: Bool { !undoStack.isEmpty }
  var canRedo: Bool { !redoStack.isEmpty }

  var formattedTime: String {
    String(format: "%d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
  }

  /// Where a region sits in the win cascade (0 = first to shimmer).
  func cascadeOrder(ofRegion region: Int) -> Int {
    regionCascadeOrder.indices.contains(region) ? regionCascadeOrder[region] : .max
  }

  // MARK: - Stroke input (tap cycle vs drag paint)

  /// One finger stroke, resolved lazily: staying inside the starting cell is
  /// a tap (cycle on release); entering a second cell engages paint mode and
  /// ✕ marks flow under the finger. The whole stroke is one undoable move.
  private struct StrokeState {
    enum PaintMode { case adding, erasing, inert }

    let origin: GridPosition
    let originState: CellDisplayState
    var visited: Set<GridPosition>
    var paintMode: PaintMode?
    var snapshotPushed = false
  }

  func strokeSample(at position: GridPosition, isFirst: Bool) {
    guard !isComplete, !isLocked, position.isInside(size: puzzle.size) else { return }

    if isFirst || strokeState == nil {
      strokeState = StrokeState(
        origin: position,
        originState: cellState(at: position),
        visited: [position]
      )
      return
    }

    guard var stroke = strokeState, !stroke.visited.contains(position) else { return }
    stroke.visited.insert(position)

    if stroke.paintMode == nil {
      stroke.paintMode = switch stroke.originState {
      case .empty: .adding
      case .marked(auto: false): .erasing
      case .marked(auto: true), .king, .wrongCross: .inert
      }
      strokeState = stroke
      paint(at: stroke.origin)
      paint(at: position)
      return
    }

    strokeState = stroke
    paint(at: position)
  }

  func strokeEnded() {
    defer { strokeState = nil }
    guard let stroke = strokeState, !isComplete, !isLocked else { return }
    guard stroke.paintMode == nil else { return }
    tapCycle(at: stroke.origin)
  }

  private func paint(at position: GridPosition) {
    guard let mode = strokeState?.paintMode else { return }
    switch mode {
    case .adding:
      guard cellState(at: position) == .empty else { return }
      pushSnapshotForStroke()
      manualMarks.insert(position)
    case .erasing:
      guard cellState(at: position) == .marked(auto: false) else { return }
      pushSnapshotForStroke()
      manualMarks.remove(position)
    case .inert:
      return
    }
    markTick &+= 1
    interactionTick &+= 1
    startTimerIfNeeded()
  }

  /// The stroke's snapshot lands right before its first real mutation,
  /// so a paint that touches nothing never leaves a no-op undo entry.
  private func pushSnapshotForStroke() {
    guard strokeState?.snapshotPushed == false else { return }
    strokeState?.snapshotPushed = true
    pushSnapshot()
  }

  // MARK: - Tap cycle

  private var tapOrder: TapCycleOrder {
    TapCycleOrder(rawValue: UserDefaults.standard.string(forKey: GameSettingsKey.tapOrder) ?? "")
      ?? .markFirst
  }

  private func tapCycle(at position: GridPosition) {
    switch (cellState(at: position), tapOrder) {
    case (.wrongCross, _):
      // Truthful information stays — acknowledge, change nothing.
      warningTick &+= 1

    case (.empty, .markFirst):
      placeMark(at: position)
    case (.empty, .kingFirst):
      attemptKing(at: position)

    case (.marked, .markFirst):
      attemptKing(at: position)
    case (.marked(let auto), .kingFirst):
      if auto {
        // An auto ✕ is justified by a living king — it can't be cleared.
        warningTick &+= 1
      } else {
        removeMark(at: position)
      }

    case (.king, .markFirst):
      removeKing(at: position)
    case (.king, .kingFirst):
      removeKing(at: position, replacingWithMark: true)
    }
  }

  private func placeMark(at position: GridPosition) {
    pushSnapshot()
    manualMarks.insert(position)
    markTick &+= 1
    interactionTick &+= 1
    startTimerIfNeeded()
  }

  private func removeMark(at position: GridPosition) {
    pushSnapshot()
    manualMarks.remove(position)
    markTick &+= 1
    interactionTick &+= 1
    startTimerIfNeeded()
  }

  private func removeKing(at position: GridPosition, replacingWithMark: Bool = false) {
    pushSnapshot()
    kings.remove(position)
    if replacingWithMark { manualMarks.insert(position) }
    rebuildAutoMarks()
    markTick &+= 1
    interactionTick &+= 1
  }

  /// Kings are validated against the stored unique solution, not against
  /// current constraint satisfaction: a locally "legal" king on the wrong
  /// cell still costs a heart — and leaves a truthful red ✕ behind.
  private func attemptKing(at position: GridPosition) {
    startTimerIfNeeded()
    if puzzle.solution[position.row] == position.col {
      pushSnapshot()
      manualMarks.remove(position)
      kings.insert(position)
      rebuildAutoMarks()
      lastPlacedKing = position
      placeTick &+= 1
      interactionTick &+= 1
      checkCompletion()
    } else {
      // No snapshot: the red cross is permanent by design; undo skips it.
      manualMarks.remove(position)
      wrongCrosses.insert(position)
      hearts -= 1
      errorTick &+= 1
      interactionTick &+= 1
      shake(position)
      if hearts <= 0 {
        isLocked = true
        onPuzzleFailed?()
      }
    }
  }

  private func shake(_ position: GridPosition) {
    shakeTask?.cancel()
    shakingCell = position
    shakeTask = Task { [weak self] in
      try? await Task.sleep(for: .seconds(0.5))
      guard !Task.isCancelled else { return }
      self?.shakingCell = nil
    }
  }

  /// Every placed king shadows its row, column, region, and 8 neighbors.
  /// Recomputed as a whole on every king change — union semantics for free.
  private func rebuildAutoMarks() {
    var marks: Set<GridPosition> = []
    for king in kings {
      for c in 0..<puzzle.size {
        marks.insert(GridPosition(row: king.row, col: c))
      }
      for r in 0..<puzzle.size {
        marks.insert(GridPosition(row: r, col: king.col))
      }
      let region = puzzle.region(at: king)
      for r in 0..<puzzle.size {
        for c in 0..<puzzle.size where puzzle.regions[r][c] == region {
          marks.insert(GridPosition(row: r, col: c))
        }
      }
      for neighbor in king.allNeighbors where neighbor.isInside(size: puzzle.size) {
        marks.insert(neighbor)
      }
    }
    marks.subtract(kings)
    autoMarks = marks
  }

  // MARK: - Undo / Redo

  private func currentSnapshot() -> Snapshot {
    Snapshot(kings: kings, manualMarks: manualMarks)
  }

  private func pushSnapshot() {
    undoStack.append(currentSnapshot())
    redoStack.removeAll()
  }

  func undo() {
    guard let snapshot = undoStack.popLast() else { return }
    redoStack.append(currentSnapshot())
    restore(snapshot)
  }

  func redo() {
    guard let snapshot = redoStack.popLast() else { return }
    undoStack.append(currentSnapshot())
    restore(snapshot)
  }

  private func restore(_ snapshot: Snapshot) {
    kings = snapshot.kings
    manualMarks = snapshot.manualMarks
    rebuildAutoMarks()
    undoTick &+= 1
    interactionTick &+= 1
  }

  // MARK: - Hearts

  /// Back to three hearts and an unlocked board. The session decides what
  /// the refill costs (daily hints) before calling this.
  func refillHearts() {
    hearts = 3
    isLocked = false
    interactionTick &+= 1
  }

  // MARK: - Timer

  /// Starts on the first interaction, not on appear — thinking is free.
  private func startTimerIfNeeded() {
    guard timerTask == nil, !isComplete, !isLocked else { return }
    timerTask = Task { [weak self] in
      let clock = ContinuousClock()
      while !Task.isCancelled {
        try? await clock.sleep(for: .seconds(1))
        guard !Task.isCancelled, let self else { return }
        if !self.isTimerPaused, !self.isComplete, !self.isLocked {
          self.elapsedSeconds += 1
        }
      }
    }
  }

  /// Paused while the app is backgrounded or the settings sheet is open.
  func setTimerPaused(_ paused: Bool) {
    isTimerPaused = paused
  }

  // MARK: - Win

  private func checkCompletion() {
    // Wrong kings never persist, so N kings on the board IS the solution.
    guard kings.count == puzzle.size else { return }
    isComplete = true
    timerTask?.cancel()
    prepareCascade()
    winTask?.cancel()
    winTask = Task { [weak self] in
      await self?.runWinSequence()
    }
  }

  /// Regions shimmer outward from the last-placed king: nearer kings first.
  private func prepareCascade() {
    guard let origin = lastPlacedKing else {
      regionCascadeOrder = Array(0..<puzzle.size)
      return
    }
    let solutionKings = puzzle.solutionPositions   // one per row, one per region
    let rowsByDistance = (0..<puzzle.size).sorted { a, b in
      chebyshev(solutionKings[a], origin) < chebyshev(solutionKings[b], origin)
    }
    var order = Array(repeating: 0, count: puzzle.size)
    for (rank, row) in rowsByDistance.enumerated() {
      order[puzzle.region(at: solutionKings[row])] = rank
    }
    regionCascadeOrder = order
  }

  private func chebyshev(_ a: GridPosition, _ b: GridPosition) -> Int {
    max(abs(a.row - b.row), abs(a.col - b.col))
  }

  private func runWinSequence() async {
    // The final crown settles in before the board answers — the little
    // story beat of every win.
    withAnimation(Motion.calm) { winPhase = .crown }
    try? await Task.sleep(for: .seconds(WinTiming.portalOpen))

    guard !Task.isCancelled else { return }
    winPhase = .cascade
    let perRegion = max(WinTiming.minSweepStep, WinTiming.sweepTotal / Double(puzzle.size) * 0.6)
    for index in 0..<puzzle.size {
      guard !Task.isCancelled else { return }
      cascadeCount = index + 1
      cascadeTick &+= 1
      try? await Task.sleep(for: .seconds(perRegion))
    }

    guard !Task.isCancelled else { return }
    withAnimation(Motion.calm) { winPhase = .bloom }
    try? await Task.sleep(for: .seconds(WinTiming.bloom))

    guard !Task.isCancelled else { return }
    withAnimation(Motion.calm) { winPhase = .burst }
    try? await Task.sleep(for: .seconds(WinTiming.burst))

    guard !Task.isCancelled else { return }
    winPhase = .done
    onWinSequenceFinished?()
  }
}
