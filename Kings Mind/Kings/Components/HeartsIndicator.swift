//
//  HeartsIndicator.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI

/// The three lives, shown beneath the level label. Lost hearts hollow out
/// with a soft break; the row never changes size, so the toolbar stays still.
struct HeartsIndicator: View {
  let hearts: Int

  var body: some View {
    HStack(spacing: 5) {
      ForEach(0..<3, id: \.self) { index in
        heart(filled: index < hearts)
      }
    }
    .animation(Motion.snappy, value: hearts)
  }

  private func heart(filled: Bool) -> some View {
    Image(systemName: filled ? "heart.fill" : "heart")
      .font(.caption)
      .fontWeight(.bold)
      .foregroundStyle(filled ? .white : .white.opacity(0.35))
      .contentTransition(.symbolEffect(.replace))
      .scaleEffect(filled ? 1 : 0.86)
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    VStack(spacing: 16) {
      HeartsIndicator(hearts: 3)
      HeartsIndicator(hearts: 2)
      HeartsIndicator(hearts: 1)
      HeartsIndicator(hearts: 0)
    }
  }
}
