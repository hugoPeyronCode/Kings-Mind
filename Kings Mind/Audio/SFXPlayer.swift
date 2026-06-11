//
//  SFXPlayer.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import AVFoundation
import Foundation

enum SFXEvent: String, CaseIterable {
  case pathTick = "sfx_path_tick"
  case win = "sfx_win"
  case hint = "sfx_hint"
  case banner = "sfx_banner"
  case goalReached = "sfx_goal_reached"
  case uiTap = "sfx_ui_tap"
  case error = "sfx_error"
}

/// Preloaded pool of one AVAudioPlayer per event.
/// Events without a bundled file resolve to nil and play() is a silent no-op.
@MainActor
final class SFXPlayer {
  var volume: Double {
    didSet { applyVolume() }
  }

  private var players: [SFXEvent: AVAudioPlayer] = [:]
  private var lastPlayed: [SFXEvent: Date] = [:]
  /// pathTick can fire on every drag frame; keep it gentle.
  private let minTickSpacing: TimeInterval = 0.05

  /// True when at least one sound file shipped — used to lazily activate the audio session.
  var hasAnySounds: Bool { !players.isEmpty }

  init(volume: Double) {
    self.volume = volume
    for event in SFXEvent.allCases {
      guard let url = AudioCatalog.sfxURL(named: event.rawValue),
            let player = try? AVAudioPlayer(contentsOf: url)
      else { continue }
      player.prepareToPlay()
      players[event] = player
    }
    applyVolume()
  }

  func play(_ event: SFXEvent) {
    guard let player = players[event] else { return }
    if event == .pathTick {
      let now = Date()
      if let last = lastPlayed[event], now.timeIntervalSince(last) < minTickSpacing { return }
      lastPlayed[event] = now
    }
    player.currentTime = 0
    player.play()
  }

  private func applyVolume() {
    for player in players.values {
      player.volume = Float(volume)
    }
  }
}
