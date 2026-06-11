//
//  GameSessionView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// The `.game` scene: toolbar, the current puzzle, and the banners
/// (intro, victory, wind-down interlude, out-of-hearts).
struct GameSessionView: View {
  let session: GameSessionViewModel
  let glassNamespace: Namespace.ID
  let onExit: () -> Void

  @State private var showSettings = false
  @Environment(AudioManager.self) private var audio
  @Environment(\.scenePhase) private var scenePhase
  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true

  var body: some View {
    ZStack {
      VStack(spacing: 0) {
        GameToolbar(
          difficulty: session.currentDifficulty,
          levelNumber: session.currentLevelNumber,
          totalLevels: session.levelCount,
          hearts: session.levelViewModel?.hearts ?? 3,
          glassNamespace: glassNamespace,
          onBack: onExit,
          onSettings: { showSettings = true }
        )
        .padding(.top, 8)

        DailyGoalBar(mode: .compact)
          .padding(.top, 10)

        // Recede behind the intro/interlude banner: avoids the board fighting
        // the banner's glass for attention.
        boardLayer
          .opacity(gridRecedes ? 0.35 : 1)
          .blur(radius: gridRecedes ? 5 : 0)
          .animation(Motion.calm, value: session.flow)
      }

      bannerLayer
        .zIndex(2)
    }
    .sensoryFeedback(.impact(weight: .light), trigger: session.flow) { _, _ in hapticsEnabled }
    .onChange(of: session.flow) { _, new in
      if new == .intro || new == .celebrating { audio.play(.banner) }
    }
    .onChange(of: showSettings) { _, open in
      session.levelViewModel?.setTimerPaused(open)
    }
    .onChange(of: scenePhase) { _, phase in
      session.levelViewModel?.setTimerPaused(phase != .active || showSettings)
    }
    .sheet(isPresented: $showSettings) {
      GameSettingsView(hapticsEnabled: $hapticsEnabled)
        .presentationDetents([.fraction(0.45), .medium])
        .presentationBackground(.thinMaterial)
        .presentationCornerRadius(28)
    }
  }

  @ViewBuilder
  private var boardLayer: some View {
    if let levelViewModel = session.levelViewModel {
      KingsBoardView(
        viewModel: levelViewModel,
        isInteractive: session.flow == .playing
      )
      // Fresh identity per puzzle: clears per-level view state (captions)
      // and stops onChange tick comparisons leaking across view models.
      .id(levelViewModel.puzzle.id)
    } else {
      // First puzzle still generating behind the intro banner.
      boardPlaceholder
    }
  }

  private var boardPlaceholder: some View {
    RoundedRectangle(cornerRadius: 14, style: .continuous)
      .fill(.black.opacity(0.18))
      .aspectRatio(1, contentMode: .fit)
      .padding(.horizontal, 16)
      .frame(maxHeight: .infinity)
      .phaseAnimator([0.5, 0.9]) { view, opacity in
        view.opacity(opacity)
      } animation: { _ in
        .easeInOut(duration: 1.1)
      }
  }

  private var gridRecedes: Bool {
    session.flow == .intro || session.flow == .interlude || session.flow == .failed
  }

  @ViewBuilder
  private var bannerLayer: some View {
    switch session.flow {
    case .intro:
      LevelBanner(
        style: .intro(
          levelNumber: session.currentLevelNumber,
          difficulty: session.currentDifficulty,
          worldName: session.currentWorld?.name
        ),
        glassNamespace: glassNamespace
      )
      .transition(bannerTransition)

    case .celebrating:
      LevelBanner(
        style: .victory(
          message: session.victoryMessage,
          neuronsEarned: session.victoryNeurons
        ),
        glassNamespace: glassNamespace
      ) {
        session.advance()
      }
      .transition(bannerTransition)

    case .interlude:
      LevelBanner(
        style: .interlude(text: session.interludeText),
        glassNamespace: glassNamespace
      ) {
        session.advance()
      }
      .transition(bannerTransition)

    case .failed:
      LevelBanner(
        style: .failed,
        glassNamespace: glassNamespace,
        refillDisabled: !session.canAffordRefill,
        onRefill: { session.refillHearts() },
        onRestart: { session.restartPuzzle() }
      )
      .transition(bannerTransition)

    case .playing, .finished:
      EmptyView()
    }
  }

  /// The glass morph does the spatial work (PLAY pill → banner, banner → banner);
  /// the transition itself stays a calm fade.
  private var bannerTransition: AnyTransition {
    .asymmetric(
      insertion: .opacity.combined(with: .scale(scale: 0.96)),
      removal: .opacity.combined(with: .offset(y: -16))
    )
  }
}

#Preview {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()
    GameSessionView(
      session: GameSessionViewModel(
        mode: .morningBoost,
        progress: PreviewContainer.store
      ),
      glassNamespace: namespace,
      onExit: {}
    )
  }
  .environment(PreviewContainer.store)
  .environment(AudioManager())
}
