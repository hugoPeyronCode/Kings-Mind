//
//  GameSessionViewModel.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// Orchestrates a play session of generated puzzles:
/// intro banner → playing → win celebration → (wind-down interlude) → next.
/// Each SessionMode runs its own script:
/// - journey: endless, persistent ladder, JourneyCurve difficulty
/// - morningBoost: fixed 10-level ramp, easy → hard
/// - sleep: endless, gentle, research-based interludes, growing screen dim
/// - sharpen: 8 adaptive levels hunting the player's edge, ending on a win
///
/// Puzzles generate off the main actor; the intro banner covers the first
/// one and the next is prefetched while the current one is being played.
@MainActor
@Observable
final class GameSessionViewModel {
  enum LevelFlowPhase: Equatable {
    case intro        // banner visible, input locked
    case playing
    case celebrating  // victory banner visible
    case interlude    // sleep-mode wind-down message
    case failed       // out of hearts — refill or restart
    case finished
  }

  /// The fixed wake-up ramp ("start easy, end up hard").
  static let morningRamp: [Difficulty] = [
    .easy, .easy, .easy, .medium, .medium, .medium, .hard, .hard, .hard, .hard,
  ]
  /// Sharpen: warm-up, six adaptive levels, one peak-end finisher.
  static let sharpenLength = 8

  let mode: SessionMode
  private(set) var levelIndex = 0
  /// Nil only while the very first puzzle is still generating.
  private(set) var levelViewModel: KingsViewModel?
  private(set) var flow: LevelFlowPhase = .intro
  private(set) var victoryMessage = CalmCopy.victories[0]
  private(set) var interludeText = ""
  private(set) var lastAward: ProgressStore.AwardResult?
  var onSessionEnd: (() -> Void)?
  /// Journey only: fires when a new world begins (right after each boss).
  var onWorldChange: ((JourneyWorld) -> Void)?

  private let progress: ProgressStore?
  /// Journey resumes the lifetime ladder; other modes count from 1 per session.
  private let baseLevelNumber: Int
  /// Salts the per-session randomness (sleep difficulties, interlude picks).
  private let sessionSeed: UInt64
  private var flowTask: Task<Void, Never>?
  /// The puzzle being generated ahead of time, keyed by level index.
  private var pendingPuzzle: (index: Int, task: Task<KingsPuzzle, Never>)?

  // Sharpen: adaptive state, adjusted after every level (see adaptSharpen).
  private var sharpenTier: Difficulty = .easy
  private var sharpenPeak: Difficulty = .easy
  private var cleanLevels = 0
  private var levelHintsSpent = 0
  private var sessionHintsSpent = 0

  // Sleep: interlude pacing.
  private var interludesShown = 0

  var currentPuzzle: KingsPuzzle? { levelViewModel?.puzzle }

  /// Derived from the mode script, valid before generation finishes —
  /// the intro banner and toolbar need them immediately.
  var currentLevelNumber: Int { baseLevelNumber + levelIndex }
  var currentDifficulty: Difficulty { difficultyForLevel(at: levelIndex) }

  /// The place the Journey is currently traveling through (nil off-journey).
  var currentWorld: JourneyWorld? {
    mode == .journey ? JourneyAtlas.world(forLevel: currentLevelNumber) : nil
  }

  var victoryNeurons: Int { lastAward?.neurons ?? currentDifficulty.neuronReward }

  /// Total levels in this session — nil means endless.
  var levelCount: Int? {
    switch mode {
    case .journey, .sleep: nil
    case .morningBoost: Self.morningRamp.count
    case .sharpen: Self.sharpenLength
    }
  }

  /// A heart refill costs 2 of the day's hints (free when unconnected, e.g. previews).
  static let refillHintCost = 2

  var canAffordRefill: Bool {
    guard let progress else { return true }
    return progress.today.hintsRemaining >= Self.refillHintCost
  }

  /// Extra dim the game adds over the theme scrim; the win burst lifts it.
  /// Sleep mode darkens a little more with every level — light works
  /// against melatonin, so the night gets progressively dimmer.
  var sceneDimOpacity: Double {
    let sleepExtra = mode == .sleep ? min(0.25, Double(levelIndex) * 0.04) : 0
    switch levelViewModel?.winPhase ?? .none {
    case .none, .crown, .cascade: return 0.2 + sleepExtra
    case .bloom: return 0.12 + sleepExtra
    case .burst, .done: return 0.05 + sleepExtra
    }
  }

  init(mode: SessionMode, progress: ProgressStore? = nil) {
    self.mode = mode
    self.progress = progress
    let base = mode == .journey ? (progress?.journeyNextLevelNumber ?? 1) : 1
    baseLevelNumber = base
    sessionSeed = UInt64.random(in: .min ... .max)
    let startTier = Self.sharpenStartTier(grade: progress?.profile.sharpenGrade ?? 1)
    sharpenTier = startTier
    sharpenPeak = startTier

    startGenerating(index: 0)
    scheduleIntro(installing: 0)
  }

  /// Skips the banner's auto-advance wait (banner tap).
  func advance() {
    switch flow {
    case .celebrating: moveOn()
    case .interlude: proceedToNextLevel()
    default: break
    }
  }

  // MARK: - Mode scripts

  private var introHold: Double {
    switch mode {
    case .journey: 0.9
    case .morningBoost: 0.7   // brisk — it's a wake-up
    case .sleep: 2.0          // unhurried
    case .sharpen: 0.9
    }
  }

  private var victoryHold: Double {
    mode == .sleep ? 3.2 : WinTiming.victoryAutoAdvance
  }

  private func difficultyForLevel(at index: Int) -> Difficulty {
    switch mode {
    case .journey:
      return JourneyCurve.difficulty(forLevel: baseLevelNumber + index)

    case .morningBoost:
      return Self.morningRamp[min(index, Self.morningRamp.count - 1)]

    case .sleep:
      return Self.sleepDifficulty(index: index, seed: sessionSeed)

    case .sharpen:
      if index == 0 { return sharpenTier.easier }                       // warm-up
      if index == Self.sharpenLength - 1 { return sharpenPeak.easier }  // peak-end finisher
      return sharpenTier
    }
  }

  /// Sharpen sessions open at the player's stored grade (1...6).
  private static func sharpenStartTier(grade: Int) -> Difficulty {
    switch grade {
    case ..<2: .easy
    case ..<4: .medium
    default: .hard
    }
  }

  /// Gentle and varied, never hard: variety keeps the "cognitive shuffle"
  /// working, low effort keeps arousal down.
  private static func sleepDifficulty(index: Int, seed: UInt64) -> Difficulty {
    var rng = SeededRandom(seed: seed &+ UInt64(index) &* 0x9E37_79B9)
    return Double.random(in: 0..<1, using: &rng) < 0.65 ? .easy : .medium
  }

  /// Push the edge after a clean solve, back off after a struggle —
  /// keeps the session inside the flow channel.
  private func adaptSharpen() {
    let heartsLost = levelViewModel?.heartsLost ?? 0
    if levelHintsSpent == 0 && heartsLost == 0 {
      cleanLevels += 1
      sharpenTier = sharpenTier.harder
    } else if levelHintsSpent > 0 || heartsLost >= 2 {
      sharpenTier = sharpenTier.easier
    }
    if sharpenTier.tierIndex > sharpenPeak.tierIndex {
      sharpenPeak = sharpenTier
    }
  }

  /// A strong session raises the stored grade, a struggling one lowers it,
  /// so the next session opens at the right edge.
  private func finalizeSharpenGrade() {
    guard mode == .sharpen, let progress else { return }
    var grade = progress.profile.sharpenGrade
    if cleanLevels >= 5 {
      grade += 1
    } else if sessionHintsSpent >= 3 || cleanLevels <= 1 {
      grade -= 1
    }
    progress.updateSharpenGrade(grade)
  }

  // MARK: - Puzzle generation (off-main, prefetched)

  private func startGenerating(index: Int) {
    guard pendingPuzzle?.index != index else { return }
    let number = baseLevelNumber + index
    let difficulty = difficultyForLevel(at: index)
    pendingPuzzle = (index, Task.detached(priority: .userInitiated) {
      KingsGenerator.generate(number: number, difficulty: difficulty)
    })
  }

  /// Sharpen's next difficulty is only known after adaptation, so its
  /// prefetch fires from celebrate(); the other modes are deterministic.
  private func prefetchNext() {
    guard mode != .sharpen else { return }
    if let levelCount, levelIndex + 1 >= levelCount { return }
    startGenerating(index: levelIndex + 1)
  }

  private func installLevel(at index: Int) async {
    if pendingPuzzle?.index != index { startGenerating(index: index) }
    guard let pending = pendingPuzzle else { return }
    let puzzle = await pending.task.value
    pendingPuzzle = nil
    withAnimation(Motion.calm) {
      levelViewModel = KingsViewModel(puzzle: puzzle)
    }
    configureLevelViewModel()
  }

  private func configureLevelViewModel() {
    guard let levelViewModel else { return }
    levelHintsSpent = 0
    if let progress {
      levelViewModel.hintCount = progress.today.hintsRemaining
      levelViewModel.onHintsSpent = { [weak self, weak progress] cost in
        _ = progress?.spendHints(cost)
        self?.levelHintsSpent += cost
        self?.sessionHintsSpent += cost
      }
    }
    levelViewModel.onWinSequenceFinished = { [weak self] in
      self?.celebrate()
    }
    levelViewModel.onPuzzleFailed = { [weak self] in
      self?.handlePuzzleFailed()
    }
  }

  // MARK: - Hearts

  private func handlePuzzleFailed() {
    flowTask?.cancel()
    withAnimation(Motion.calm) { flow = .failed }
  }

  /// Refill three hearts for two daily hints and keep the board as it is —
  /// the red crosses already earned stay as honest progress.
  func refillHearts() {
    guard canAffordRefill else { return }
    if let progress {
      guard progress.spendHints(Self.refillHintCost) else { return }
      sessionHintsSpent += Self.refillHintCost
      levelHintsSpent += Self.refillHintCost
      levelViewModel?.hintCount = progress.today.hintsRemaining
    }
    levelViewModel?.refillHearts()
    withAnimation(Motion.calm) { flow = .playing }
  }

  /// Same board, clean slate, full hearts — free.
  func restartPuzzle() {
    guard let puzzle = levelViewModel?.puzzle else { return }
    withAnimation(Motion.calm) {
      levelViewModel = KingsViewModel(puzzle: puzzle.withFreshID())
    }
    configureLevelViewModel()
    withAnimation(Motion.calm) { flow = .playing }
  }

  // MARK: - Flow

  /// Holds the banner phase for its mode-paced beat, makes sure the puzzle
  /// is installed (generation usually finished during the hold), then plays.
  private func scheduleIntro(installing index: Int) {
    withAnimation(Motion.calm) { flow = .intro }
    flowTask?.cancel()
    flowTask = Task { [weak self, hold = introHold] in
      try? await Task.sleep(for: .seconds(0.35 + hold))   // banner slide-in + mode-paced hold
      guard let self, !Task.isCancelled else { return }
      await self.installLevel(at: index)
      guard !Task.isCancelled else { return }
      withAnimation(Motion.calm) { self.flow = .playing }
      self.prefetchNext()
    }
  }

  private func celebrate() {
    lastAward = progress?.awardLevelCompletion(currentDifficulty, mode: mode)
    if mode == .sharpen {
      adaptSharpen()
      if levelIndex + 1 < Self.sharpenLength { startGenerating(index: levelIndex + 1) }
    }
    let pool = mode == .sleep ? CalmCopy.sleepVictories : CalmCopy.victories
    victoryMessage = lastAward?.goalJustReached == true
      ? CalmCopy.goalReached
      : pool.randomElement() ?? pool[0]
    withAnimation(Motion.calm) { flow = .celebrating }
    flowTask?.cancel()
    flowTask = Task { [weak self, hold = victoryHold] in
      try? await Task.sleep(for: .seconds(hold))
      guard let self, !Task.isCancelled else { return }
      self.moveOn()
    }
  }

  /// Stops the victory banner's auto-advance (e.g. while the share sheet is up).
  func pauseAutoAdvance() {
    flowTask?.cancel()
  }

  private func moveOn() {
    flowTask?.cancel()
    if mode == .sleep,
       WindDownCopy.shouldShowInterlude(afterLevelsCompleted: levelIndex + 1, shown: interludesShown) {
      showInterlude()
      return
    }
    proceedToNextLevel()
  }

  private func showInterlude() {
    interludeText = WindDownCopy.message(interludeIndex: interludesShown, seed: sessionSeed)
    interludesShown += 1
    withAnimation(Motion.calm) { flow = .interlude }
    flowTask = Task { [weak self] in
      try? await Task.sleep(for: .seconds(8))
      guard let self, !Task.isCancelled else { return }
      self.proceedToNextLevel()
    }
  }

  private func proceedToNextLevel() {
    flowTask?.cancel()
    let next = levelIndex + 1
    if let levelCount, next >= levelCount {
      finalizeSharpenGrade()
      flow = .finished
      onSessionEnd?()
      return
    }
    levelIndex = next
    let nextNumber = baseLevelNumber + next
    if mode == .journey, JourneyAtlas.entersNewWorld(atLevel: nextNumber) {
      onWorldChange?(JourneyAtlas.world(forLevel: nextNumber))
    }
    scheduleIntro(installing: next)
  }
}
