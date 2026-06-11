//
//  KingsBoardView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// One puzzle of Kings: the kings-remaining caption, the board, and the
/// control row. Owned by GameSessionView, which provides toolbar and banners.
struct KingsBoardView: View {
  let viewModel: KingsViewModel
  var isInteractive: Bool = true

  @State private var caption: String?
  @State private var captionTask: Task<Void, Never>?
  @Environment(AudioManager.self) private var audio
  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true
  @AppStorage(GameSettingsKey.autoX) private var autoXEnabled = true
  @AppStorage(GameSettingsKey.lettersMode) private var lettersMode = false

  var body: some View {
    VStack(spacing: 0) {
      Spacer()

      statusLine
        .padding(.bottom, 14)

      board
        .padding(.horizontal, 16)

      Spacer()

      controlRow
        .padding(.bottom, 30)
        .overlay(alignment: .top) {
          captionView
            .offset(y: -52)
        }
    }
    .allowsHitTesting(isInteractive)
    .modifier(KingsHaptics(viewModel: viewModel, enabled: hapticsEnabled))
    .onAppear { viewModel.autoXVisible = autoXEnabled }
    .onChange(of: autoXEnabled) { _, enabled in
      viewModel.autoXVisible = enabled
    }
    .onChange(of: viewModel.interactionTick) {
      audio.play(.pathTick)
    }
    .onChange(of: viewModel.cascadeTick) {
      audio.play(.pathTick)
    }
    .onChange(of: viewModel.errorTick) {
      audio.play(.error)
    }
    .onChange(of: viewModel.winPhase) { _, new in
      if new == .burst { audio.play(.win) }
    }
  }

  // MARK: - Components

  private var statusLine: some View {
    HStack(spacing: 6) {
      Image(systemName: "crown.fill")
        .font(.caption)
      Text("\(viewModel.kingsRemaining) to place")
        .contentTransition(.numericText())
    }
    .font(.subheadline)
    .fontWeight(.bold)
    .fontDesign(.rounded)
    .foregroundStyle(.white.opacity(0.85))
    .padding(.horizontal, 14)
    .padding(.vertical, 6)
    .background(.black.opacity(0.3), in: .capsule)
    .animation(Motion.snappy, value: viewModel.kingsRemaining)
  }

  private var board: some View {
    GeometryReader { proxy in
      let cellSize = floor(min(
        proxy.size.width / CGFloat(viewModel.puzzle.size),
        proxy.size.height / CGFloat(viewModel.puzzle.size)
      ))
      let boardSide = cellSize * CGFloat(viewModel.puzzle.size)

      KingsGridView(
        viewModel: viewModel,
        cellSize: cellSize,
        showsLetters: lettersMode
      )
      .frame(width: boardSide, height: boardSide)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    .aspectRatio(1, contentMode: .fit)
  }

  private var controlRow: some View {
    HStack(spacing: 16) {
      BoosterButton(icon: "arrow.uturn.backward", isLocked: !viewModel.canUndo, tapWhileDisabled: true) {
        guard viewModel.canUndo else {
          showCaption("Nothing to undo")
          return
        }
        viewModel.undo()
      }

      BoosterButton(icon: "arrow.uturn.forward", isLocked: !viewModel.canRedo) {
        viewModel.redo()
      }

      BoosterButton(icon: "lightbulb.fill", count: viewModel.hintCount, tapWhileDisabled: true) {
        // The guided tactical hint arrives with the hint overlay (Phase 6).
        showCaption("Hints are on their way")
      }
    }
  }

  @ViewBuilder
  private var captionView: some View {
    if let caption {
      Text(caption)
        .font(.caption)
        .fontWeight(.semibold)
        .fontDesign(.rounded)
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassEffect(.regular.tint(.black.opacity(0.25)), in: .capsule)
        .transition(.opacity.combined(with: .offset(y: 8)))
    }
  }

  private func showCaption(_ text: String) {
    captionTask?.cancel()
    withAnimation(Motion.calm) { caption = text }
    captionTask = Task {
      try? await Task.sleep(for: .seconds(2.8))
      guard !Task.isCancelled else { return }
      withAnimation(Motion.calm) { caption = nil }
    }
  }
}

/// Every haptic of one puzzle, in play order. Lives in its own modifier with
/// typed helpers — inlining the whole chain blows up body type-checking.
private struct KingsHaptics: ViewModifier {
  let viewModel: KingsViewModel
  let enabled: Bool

  func body(content: Content) -> some View {
    content
      // Placing kings: a crescendo — each crown lands deeper as the board fills.
      .sensoryFeedback(trigger: viewModel.placeTick) { _, _ in placeFeedback }
      // Marks: featherweight notes.
      .sensoryFeedback(trigger: viewModel.markTick) { _, _ in
        enabled ? .impact(weight: .light, intensity: 0.5) : nil
      }
      // Undo/redo: soft, cushioned.
      .sensoryFeedback(trigger: viewModel.undoTick) { _, _ in
        enabled ? .impact(flexibility: .soft, intensity: 0.55) : nil
      }
      // A wrong king costs a heart.
      .sensoryFeedback(trigger: viewModel.errorTick) { _, _ in
        enabled ? .error : nil
      }
      // Tapping truthful-but-inert cells (red crosses, justified auto ✕).
      .sensoryFeedback(trigger: viewModel.warningTick) { _, _ in
        enabled ? .warning : nil
      }
      // Win cascade: one beat per shimmering region, rising tap to thump.
      .sensoryFeedback(trigger: viewModel.cascadeTick) { _, _ in cascadeFeedback }
      .sensoryFeedback(trigger: viewModel.winPhase) { _, new in
        guard enabled else { return nil }
        switch new {
        case .crown: return .success
        case .burst: return .impact(weight: .heavy, intensity: 1.0)
        default: return nil
        }
      }
  }

  private var placeFeedback: SensoryFeedback? {
    guard enabled else { return nil }
    let progress = viewModel.fillProgress
    let weight: SensoryFeedback.Weight = progress > 0.85 ? .heavy : progress > 0.5 ? .medium : .light
    return .impact(weight: weight, intensity: 0.4 + 0.6 * progress)
  }

  private var cascadeFeedback: SensoryFeedback? {
    guard enabled else { return nil }
    let progress = Double(viewModel.cascadeCount) / Double(max(viewModel.puzzle.size, 1))
    let weight: SensoryFeedback.Weight = progress > 0.66 ? .heavy : progress > 0.33 ? .medium : .light
    return .impact(weight: weight, intensity: 0.4 + 0.6 * progress)
  }
}

#Preview("Light") {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()
    KingsBoardView(viewModel: KingsViewModel())
  }
  .environment(AudioManager())
  .preferredColorScheme(.light)
}

#Preview("Dark") {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()
    KingsBoardView(viewModel: KingsViewModel())
  }
  .environment(AudioManager())
  .preferredColorScheme(.dark)
}
