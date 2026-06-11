//
//  GameSettingsView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

struct GameSettingsView: View {
  @Binding var hapticsEnabled: Bool
  @AppStorage(GameSettingsKey.autoX) private var autoXEnabled = true
  @AppStorage(GameSettingsKey.tapOrder) private var tapOrder: TapCycleOrder = .markFirst
  @AppStorage(GameSettingsKey.lettersMode) private var lettersMode = false
  @Environment(\.dismiss) private var dismiss
  @Environment(\.appTheme) private var theme

  var body: some View {
    VStack(spacing: 20) {
      header

      VStack(spacing: 12) {
        SettingRow(title: "Haptics", systemImage: "waveform") {
          Toggle("", isOn: $hapticsEnabled)
            .labelsHidden()
            .tint(theme.accent)
        }

        SettingRow(title: "Auto-X", systemImage: "xmark.square") {
          Toggle("", isOn: $autoXEnabled)
            .labelsHidden()
            .tint(theme.accent)
        }

        SettingRow(title: "Tap Places", systemImage: "hand.tap.fill") {
          Picker("", selection: $tapOrder) {
            ForEach(TapCycleOrder.allCases) { order in
              Text(order.rawValue).tag(order)
            }
          }
          .pickerStyle(.segmented)
          .frame(maxWidth: 200)
        }

        SettingRow(title: "Region Letters", systemImage: "textformat.abc") {
          Toggle("", isOn: $lettersMode)
            .labelsHidden()
            .tint(theme.accent)
        }
      }
      .padding(.horizontal)

      Spacer(minLength: 0)
    }
    .padding(.top, 24)
    .sensoryFeedback(.selection, trigger: hapticsEnabled) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: autoXEnabled) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: tapOrder) { _, _ in hapticsEnabled }
    .sensoryFeedback(.selection, trigger: lettersMode) { _, _ in hapticsEnabled }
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
}

private struct SettingRow<Content: View>: View {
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

#Preview("Dark") {
  StatefulPreviewWrapper(true) { state in
    ZStack {
      Image(uiImage: .background1)
        .resizable()
        .scaledToFill()
        .ignoresSafeArea()
      Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()

      GameSettingsView(hapticsEnabled: state)
    }
  }
  .preferredColorScheme(.dark)
}

#Preview("Light") {
  StatefulPreviewWrapper(true) { state in
    ZStack {
      Image(uiImage: .background1)
        .resizable()
        .scaledToFill()
        .ignoresSafeArea()
      Rectangle().fill(.black.opacity(0.35)).ignoresSafeArea()

      GameSettingsView(hapticsEnabled: state)
    }
  }
  .preferredColorScheme(.light)
}

/// Tiny helper that gives previews mutable state for `@Binding` parameters.
private struct StatefulPreviewWrapper<Value, Content: View>: View {
  @State private var value: Value
  let content: (Binding<Value>) -> Content

  init(_ initial: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
    self._value = State(initialValue: initial)
    self.content = content
  }

  var body: some View {
    content($value)
  }
}
