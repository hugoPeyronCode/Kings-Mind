//
//  SessionMode.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 11/06/2026.
//

import Foundation

/// The four ways to play. Each runs its own script inside
/// GameSessionViewModel and keeps its own progression in PlayerProfile.
enum SessionMode: String, Equatable {
  /// The main mode: endless levels on a persistent ladder, with an
  /// unpredictable difficulty curve tuned for retention (see JourneyCurve).
  case journey
  /// Ten levels from gentle to sharp — a fixed wake-up ramp.
  case morningBoost
  /// Endless, gentle, never hard. Wind-down interludes between levels
  /// apply sleep-onset research (see WindDownCopy).
  case sleep
  /// A short adaptive session that hunts the edge of your ability and
  /// ends on a win (cognitive priming + peak-end).
  case sharpen
}
