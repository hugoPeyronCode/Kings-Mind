//
//  ThemeBackgroundView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// The single persistent background behind every scene.
/// Crossfades when the theme changes; never moves during scene transitions.
struct ThemeBackgroundView: View {
  let theme: AppTheme

  var body: some View {
    ZStack {
      content
        .id(theme.id)
        .transition(.opacity)
    }
    .animation(.smooth(duration: 1.0), value: theme.id)
    .ignoresSafeArea()
  }

  @ViewBuilder
  private var content: some View {
    switch theme.background {
    case .image(let resource):
      Image(resource)
        .resizable()
        .scaledToFill()
        .ignoresSafeArea()
    case .procedural(let kind):
      ProceduralBackgroundView(kind: kind)
    case .photo(let name, let fallback):
      // Journey worlds: the photo appears as soon as the asset is dropped in.
      if let image = UIImage(named: name) {
        Image(uiImage: image)
          .resizable()
          .scaledToFill()
          .ignoresSafeArea()
      } else {
        ProceduralBackgroundView(kind: fallback)
      }
    case .video(_, let fallback):
      // Video backgrounds are data-ready; render their procedural fallback until files ship.
      ProceduralBackgroundView(kind: fallback)
    }
  }
}

#Preview("Mountain") {
  ThemeBackgroundView(theme: ThemeCatalog.mountain)
}

#Preview("Aurora") {
  ThemeBackgroundView(theme: ThemeCatalog.aurora)
}

#Preview("Ocean") {
  ThemeBackgroundView(theme: ThemeCatalog.ocean)
}
