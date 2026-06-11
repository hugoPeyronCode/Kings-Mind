//
//  BoosterButton.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 27/05/2026.
//

import SwiftUI

struct BoosterButton: View {
  let icon: String
  var count: Int? = nil
  /// Smallest `count` at which the button is still usable (e.g. a hint costing 2).
  var minCount: Int = 1
  var isActive: Bool = false
  var isLocked: Bool = false
  /// Keep taps working while visually disabled, so the action can explain why
  /// (e.g. "out of hints") instead of staying silent.
  var tapWhileDisabled: Bool = false
  let action: () -> Void

  @Environment(\.appTheme) private var theme

  private var isDisabled: Bool {
    isLocked || count.map { $0 < minCount } ?? false
  }

  var body: some View {
    // Own container: inside the shared GlassEffectContainer, the glass layer
    // composites above plain sibling views, hiding the count badges — isolate
    // the glass here and overlay the badge outside so it always sits on top.
    GlassEffectContainer {
      Button(action: action) {
        Image(systemName: icon)
          .font(.title2)
          .fontWeight(.semibold)
          .foregroundStyle(isActive ? theme.accent : .white)
          .frame(width: 60, height: 60)
          .contentShape(Circle())
      }
      .buttonStyle(.plain)
      .glassEffect(glassAppearance, in: .circle)
    }
    .overlay(alignment: .topTrailing) {
      countBadge
    }
    .disabled(isDisabled && !tapWhileDisabled)
    .opacity(isDisabled ? 0.45 : 1.0)
    .animation(.smooth(duration: 0.2), value: isActive)
  }

  private var glassAppearance: Glass {
    isActive
      ? .regular.tint(theme.accent.opacity(0.35))
      : .regular
  }

  @ViewBuilder
  private var countBadge: some View {
    if let count {
      Text("\(count)")
        .font(.caption2)
        .fontWeight(.black)
        .foregroundStyle(.black)
        .frame(width: 18, height: 18)
        .background(.white, in: .circle)
        .contentTransition(.numericText())
        .offset(x: 2, y: -2)
    }
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    HStack(spacing: 16) {
      BoosterButton(icon: "eye.fill", isActive: false) {}
      BoosterButton(icon: "eye.fill", isActive: true) {}
      BoosterButton(icon: "lightbulb.fill", count: 3) {}
      BoosterButton(icon: "lightbulb.fill", count: 0) {}
      BoosterButton(icon: "lock.fill", isLocked: true) {}
    }
  }
}
