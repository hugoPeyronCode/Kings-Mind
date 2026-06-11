//
//  AppSettingsView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Home-screen settings sheet: General, Appearance (theme picker), Sound.
struct AppSettingsView: View {
  let app: AppModel

  @Environment(\.dismiss) private var dismiss
  @Environment(\.appTheme) private var theme
  @Environment(AudioManager.self) private var audio

  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true
  @AppStorage(GameSettingsKey.autoX) private var autoXEnabled = true
  @AppStorage(GameSettingsKey.lettersMode) private var lettersMode = false

  var body: some View {
    @Bindable var audio = audio

    VStack(spacing: 16) {
      header

      ScrollView {
        VStack(spacing: 28) {
          section("General") {
            SettingsRow(title: "Haptics", systemImage: "waveform") {
              Toggle("", isOn: $hapticsEnabled)
                .labelsHidden()
                .tint(theme.accent)
            }

            SettingsRow(title: "Auto-X", systemImage: "xmark.square") {
              Toggle("", isOn: $autoXEnabled)
                .labelsHidden()
                .tint(theme.accent)
            }

            SettingsRow(title: "Region Letters", systemImage: "textformat.abc") {
              Toggle("", isOn: $lettersMode)
                .labelsHidden()
                .tint(theme.accent)
            }
          }

          section("Appearance") {
            ThemePickerView(app: app)
          }

          section("Sound") {
            SettingsRow(title: "Music", systemImage: "music.note") {
              Toggle("", isOn: $audio.musicEnabled)
                .labelsHidden()
                .tint(theme.accent)
            }

            if audio.musicEnabled {
              SettingsRow(title: "Music Volume", systemImage: "speaker.wave.2.fill") {
                Slider(value: $audio.musicVolume, in: 0...1)
                  .frame(maxWidth: 160)
                  .tint(theme.accent)
              }
            }

            SettingsRow(title: "Sound Effects", systemImage: "bell.fill") {
              Toggle("", isOn: $audio.sfxEnabled)
                .labelsHidden()
                .tint(theme.accent)
            }

            if audio.sfxEnabled {
              SettingsRow(title: "Effects Volume", systemImage: "speaker.wave.1.fill") {
                Slider(value: $audio.sfxVolume, in: 0...1)
                  .frame(maxWidth: 160)
                  .tint(theme.accent)
              }
            }
          }
        }
        .padding(.horizontal)
        .padding(.bottom, 32)
        .animation(Motion.snappy, value: audio.musicEnabled)
        .animation(Motion.snappy, value: audio.sfxEnabled)
      }
    }
    .padding(.top, 24)
    .sensoryFeedback(.selection, trigger: hapticsEnabled) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: autoXEnabled) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: lettersMode) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: audio.musicEnabled) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: audio.sfxEnabled) { _, _ in hapticsEnabled }
  }

  private var header: some View {
    HStack {
      Text("Settings")
        .font(.title2)
        .fontWeight(.bold)
        .fontDesign(.rounded)
        .foregroundStyle(.white)

      Spacer()

      Button {
        dismiss()
      } label: {
        Image(systemName: "xmark")
          .font(.title3)
          .fontWeight(.bold)
          .foregroundStyle(.white)
          .frame(width: 44, height: 44)
      }
      .buttonStyle(.glass)
    }
    .padding(.horizontal)
  }

  private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(title)
        .font(.headline)
        .fontWeight(.bold)
        .fontDesign(.rounded)
        .foregroundStyle(.white.opacity(0.7))

      content()
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }
}

private struct SettingsRow<Content: View>: View {
  let title: String
  let systemImage: String
  @ViewBuilder let trailing: () -> Content

  var body: some View {
    HStack(spacing: 12) {
      Image(systemName: systemImage)
        .font(.title3)
        .foregroundStyle(.white.opacity(0.9))
        .frame(width: 32)

      Text(title)
        .font(.headline)
        .foregroundStyle(.white)

      Spacer()

      trailing()
    }
    .padding(.vertical, 10)
    .padding(.horizontal, 16)
    .glassEffect(.regular.tint(.black.opacity(0.2)), in: .rect(cornerRadius: 18, style: .continuous))
  }
}

#Preview {
  ZStack {
    ThemeBackgroundView(theme: ThemeCatalog.mountain)
    Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()
    AppSettingsView(app: AppModel())
  }
  .environment(AudioManager())
}
