//
//  ThemePreviewCard.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// A live, scaled-down preview of a theme's background.
/// Procedural scenes animate at a relaxed 10 fps inside the card.
struct ThemePreviewCard: View {
  let theme: AppTheme
  let isSelected: Bool
  let action: () -> Void

  @AppStorage(GameSettingsKey.haptics) private var hapticsEnabled = true

  var body: some View {
    Button(action: action) {
      VStack(spacing: 8) {
        preview
          .frame(height: 96)
          .frame(maxWidth: .infinity)
          .clipShape(.rect(cornerRadius: 16, style: .continuous))
          .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
              .strokeBorder(
                isSelected ? theme.accent : .white.opacity(0.15),
                lineWidth: isSelected ? 2.5 : 1
              )
          }

        VStack(spacing: 2) {
          Text(theme.name)
            .font(.caption)
            .fontWeight(.bold)
            .fontDesign(.rounded)
            .foregroundStyle(.white)

          Text(theme.category.rawValue)
            .font(.caption2)
            .foregroundStyle(.white.opacity(0.55))
        }
      }
    }
    .buttonStyle(.plain)
    .sensoryFeedback(.selection, trigger: isSelected) { _, new in hapticsEnabled && new }
    .animation(.smooth(duration: 0.2), value: isSelected)
  }

  @ViewBuilder
  private var preview: some View {
    switch theme.background {
    case .image(let resource):
      Image(resource)
        .resizable()
        .scaledToFill()
    case .photo(let name, let fallback):
      if let image = UIImage(named: name) {
        Image(uiImage: image)
          .resizable()
          .scaledToFill()
      } else {
        ProceduralBackgroundView(kind: fallback, minimumFrameInterval: 1 / 10)
      }
    case .procedural(let kind), .video(_, let kind):
      ProceduralBackgroundView(kind: kind, minimumFrameInterval: 1 / 10)
    }
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    HStack(spacing: 16) {
      ThemePreviewCard(theme: ThemeCatalog.mountain, isSelected: true) {}
      ThemePreviewCard(theme: ThemeCatalog.aurora, isSelected: false) {}
    }
    .padding()
  }
}
