//
//  HomeToolbar.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

struct HomeToolbar: View {
  let glassNamespace: Namespace.ID
  let onSettings: () -> Void

  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true
  @State private var settingsTick = false

  var body: some View {
    ZStack {
      Text("Kings")
        .foregroundStyle(.white)
        .fontWeight(.bold)
        .font(.title)
        .fontDesign(.rounded)

      HStack {
        Spacer()
        settingsButton
      }
    }
    .padding(.horizontal, 16)
    .padding(.bottom, 12)
    .padding(.top, 60)
    .frame(maxWidth: .infinity)
    // Always the dark band, on every theme — anchors the top of the screen.
    .glassEffect(.regular.tint(.black.opacity(0.28)), in: .rect(cornerRadius: 32, style: .continuous))
    .ignoresSafeArea(edges: .top)
    .sensoryFeedback(.selection, trigger: settingsTick) { _, _ in hapticsEnabled }
  }

  private var settingsButton: some View {
    Button {
      settingsTick.toggle()
      onSettings()
    } label: {
      Image(systemName: "gearshape.fill")
        .font(.title3)
        .fontWeight(.bold)
        .foregroundStyle(.white)
        .frame(width: 44, height: 44)
        .contentShape(.circle)
    }
    .buttonStyle(.plain)
    .glassEffect(.regular, in: .circle)
    .glassEffectID("settingsButton", in: glassNamespace)
  }
}

#Preview {
  @Previewable @Namespace var namespace

  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)

    VStack {
      HomeToolbar(glassNamespace: namespace) {}
        .padding(.horizontal)
      Spacer()
    }
  }
}
