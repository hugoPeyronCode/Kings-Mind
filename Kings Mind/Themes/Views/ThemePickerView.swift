//
//  ThemePickerView.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

/// Two-column grid of live theme previews; selection persists via AppModel.
struct ThemePickerView: View {
  let app: AppModel

  private let columns = [
    GridItem(.flexible(), spacing: 14),
    GridItem(.flexible(), spacing: 14),
  ]

  var body: some View {
    LazyVGrid(columns: columns, spacing: 18) {
      ForEach(ThemeCatalog.all) { theme in
        ThemePreviewCard(theme: theme, isSelected: app.themeID == theme.id) {
          withAnimation(Motion.calm) {
            app.themeID = theme.id
          }
        }
      }
    }
  }
}

#Preview {
  ZStack {
    Color.black.ignoresSafeArea()
    ScrollView {
      ThemePickerView(app: AppModel())
        .padding()
    }
  }
}
