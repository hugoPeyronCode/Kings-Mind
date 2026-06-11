//
//  AppRootView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Owns the persistent background and switches scene UI over it,
/// so transitions only ever move glass — never the world behind it.
struct AppRootView: View {
  @State private var app = AppModel()
  @Namespace private var glassNamespace
  @Environment(ProgressStore.self) private var store
  @Environment(AudioManager.self) private var audio
  @Environment(\.scenePhase) private var scenePhase

  var body: some View {
    ZStack {
      ThemeBackgroundView(theme: app.theme)

      Rectangle()
        .fill(.black.opacity(app.theme.scrimOpacity))
        .ignoresSafeArea()

      GlassEffectContainer {
        ZStack {
          switch app.scene {
          case .home:
            homeScene
          case .game:
            gameScene
          }
        }
      }
    }
    .environment(\.appTheme, app.theme)
    .onChange(of: scenePhase) { _, newPhase in
      if newPhase == .active {
        store.refreshDayIfNeeded()
      }
    }
    .onChange(of: app.themeID) {
      audio.playMusic(playlistID: app.theme.playlistID)
    }
    .task {
      audio.playMusic(playlistID: app.theme.playlistID)
    }
  }

  private var homeScene: some View {
    HomeView(app: app, glassNamespace: glassNamespace)
      .transition(.asymmetric(
        insertion: .opacity.combined(with: .offset(y: 24)),
        removal: .opacity.combined(with: .offset(y: -24))
      ))
  }

  @ViewBuilder
  private var gameScene: some View {
    if let session = app.activeSession {
      ZStack {
        Rectangle()
          .fill(.black.opacity(session.sceneDimOpacity))
          .ignoresSafeArea()
          .animation(Motion.calm, value: session.sceneDimOpacity)

        GameSessionView(
          session: session,
          glassNamespace: glassNamespace,
          onExit: app.endGame
        )
      }
      .transition(.asymmetric(
        insertion: .opacity.combined(with: .offset(y: 40)),
        removal: .opacity.combined(with: .offset(y: 40))
      ))
    }
  }
}

#Preview {
  AppRootView()
    .environment(PreviewContainer.store)
    .environment(AudioManager())
}
