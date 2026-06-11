//
//  RegionPalette.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import SwiftUI
import UIKit

/// The ten region colors, fixed across themes — puzzle legibility beats
/// theming here. Each color ships a light and a dark variant (dark mode
/// dims and desaturates; never pure brights on black). Color is never the
/// only signal: thick region borders and the optional letters mode carry
/// identity for color-blind players.
/// Nonisolated so the solver can name colors in hint copy off the main actor.
nonisolated enum RegionPalette {
  /// RGB pairs per region index: (light, dark).
  private static let pairs: [((Double, Double, Double), (Double, Double, Double))] = [
    ((0.62, 0.45, 0.86), (0.48, 0.36, 0.66)),  // 0 purple
    ((0.95, 0.62, 0.26), (0.72, 0.48, 0.22)),  // 1 orange
    ((0.34, 0.62, 0.92), (0.28, 0.48, 0.70)),  // 2 blue
    ((0.42, 0.76, 0.46), (0.33, 0.58, 0.37)),  // 3 green
    ((0.93, 0.83, 0.34), (0.71, 0.63, 0.28)),  // 4 yellow
    ((0.94, 0.55, 0.71), (0.71, 0.42, 0.54)),  // 5 pink
    ((0.32, 0.76, 0.74), (0.26, 0.58, 0.56)),  // 6 teal
    ((0.91, 0.42, 0.38), (0.69, 0.33, 0.30)),  // 7 red
    ((0.46, 0.50, 0.88), (0.36, 0.39, 0.67)),  // 8 indigo
    ((0.71, 0.57, 0.42), (0.54, 0.44, 0.33)),  // 9 brown
  ]

  /// Spoiler-free share grid squares, aligned with the color order above
  /// (pink/teal/indigo have no square emoji — nearest distinct stand-ins).
  private static let shareEmojis = ["🟪", "🟧", "🟦", "🟩", "🟨", "⬜", "🟫", "🟥", "⬛", "🔳"]

  /// Spoken/written color names for hint copy and VoiceOver.
  private static let names = [
    "purple", "orange", "blue", "green", "yellow",
    "pink", "teal", "red", "indigo", "brown",
  ]

  static func name(forRegion index: Int) -> String {
    names[max(0, index) % names.count]
  }

  static func color(forRegion index: Int) -> Color {
    let pair = pairs[max(0, index) % pairs.count]
    return Color(uiColor: UIColor { traits in
      let rgb = traits.userInterfaceStyle == .dark ? pair.1 : pair.0
      return UIColor(red: rgb.0, green: rgb.1, blue: rgb.2, alpha: 1)
    })
  }

  static func emoji(forRegion index: Int) -> String {
    shareEmojis[max(0, index) % shareEmojis.count]
  }
}
