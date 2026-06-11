//
//  ThemeEnvironment.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import SwiftUI

extension EnvironmentValues {
  /// The active visual theme, injected at the app root.
  @Entry var appTheme: AppTheme = ThemeCatalog.fallback
}
