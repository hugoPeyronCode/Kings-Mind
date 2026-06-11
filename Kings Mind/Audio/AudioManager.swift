//
//  AudioManager.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import AVFoundation
import SwiftUI

/// Theme music playlists + game sound effects.
/// Fully placeholder-ready: with zero audio files in the bundle every call is a
/// silent no-op and the audio session is never activated.
@MainActor
@Observable
final class AudioManager {
  var musicEnabled: Bool {
    didSet {
      UserDefaults.standard.set(musicEnabled, forKey: GameSettingsKey.musicEnabled)
      musicEnabled ? playMusic(playlistID: requestedPlaylistID) : stopMusic()
    }
  }

  var musicVolume: Double {
    didSet {
      UserDefaults.standard.set(musicVolume, forKey: GameSettingsKey.musicVolume)
      musicPlayer?.volume = Float(musicVolume)
    }
  }

  var sfxEnabled: Bool {
    didSet { UserDefaults.standard.set(sfxEnabled, forKey: GameSettingsKey.sfxEnabled) }
  }

  var sfxVolume: Double {
    didSet {
      UserDefaults.standard.set(sfxVolume, forKey: GameSettingsKey.sfxVolume)
      sfx.volume = sfxVolume
    }
  }

  private let sfx: SFXPlayer
  private var musicPlayer: AVQueuePlayer?
  private var currentPlaylistID: String?
  /// Last playlist asked for — replayed when music is toggled back on.
  private var requestedPlaylistID: String?
  private var sessionActivated = false
  private var loopObserver: NSObjectProtocol?
  private var fadeTask: Task<Void, Never>?

  init() {
    let defaults = UserDefaults.standard
    musicEnabled = defaults.object(forKey: GameSettingsKey.musicEnabled) as? Bool ?? true
    musicVolume = defaults.object(forKey: GameSettingsKey.musicVolume) as? Double ?? 0.7
    sfxEnabled = defaults.object(forKey: GameSettingsKey.sfxEnabled) as? Bool ?? true
    let storedSfxVolume = defaults.object(forKey: GameSettingsKey.sfxVolume) as? Double ?? 0.8
    sfx = SFXPlayer(volume: storedSfxVolume)
    sfxVolume = storedSfxVolume
  }

  // MARK: - Music

  /// Starts (or crossfades to) the playlist; silently does nothing when the
  /// playlist has no bundled tracks.
  func playMusic(playlistID: String?) {
    requestedPlaylistID = playlistID
    guard musicEnabled, let playlistID else {
      stopMusic()
      return
    }
    guard playlistID != currentPlaylistID else { return }

    let urls = AudioCatalog.musicURLs(forPlaylist: playlistID)
    guard !urls.isEmpty else {
      stopMusic()
      return
    }

    activateSessionIfNeeded()
    fadeTask?.cancel()

    let player = AVQueuePlayer(items: urls.shuffled().map(AVPlayerItem.init))
    player.volume = 0

    if let loopObserver {
      NotificationCenter.default.removeObserver(loopObserver)
    }
    // Loop by re-enqueueing the (reshuffled) playlist when it runs dry.
    loopObserver = NotificationCenter.default.addObserver(
      forName: AVPlayerItem.didPlayToEndTimeNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      Task { @MainActor [weak self] in
        guard let self, let player = self.musicPlayer else { return }
        if player.items().count <= 1 {
          for url in urls.shuffled() {
            player.insert(AVPlayerItem(url: url), after: nil)
          }
        }
      }
    }

    musicPlayer?.pause()
    musicPlayer = player
    currentPlaylistID = playlistID
    player.play()
    fade(player, to: Float(musicVolume), over: 1.5)
  }

  func stopMusic(fadeOut: TimeInterval = 1.0) {
    currentPlaylistID = nil
    guard let player = musicPlayer else { return }
    musicPlayer = nil
    fadeTask?.cancel()
    fadeTask = Task {
      let steps = 12
      let start = player.volume
      for step in 1...steps {
        guard !Task.isCancelled else { return }
        player.volume = start * Float(1 - Double(step) / Double(steps))
        try? await Task.sleep(for: .seconds(fadeOut / Double(steps)))
      }
      player.pause()
    }
  }

  // MARK: - SFX

  func play(_ event: SFXEvent) {
    guard sfxEnabled, sfx.hasAnySounds else { return }
    activateSessionIfNeeded()
    sfx.play(event)
  }

  // MARK: - Session

  /// Ambient + mixWithOthers: never interrupts the player's own music or podcasts.
  private func activateSessionIfNeeded() {
    guard !sessionActivated else { return }
    sessionActivated = true
    try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
    try? AVAudioSession.sharedInstance().setActive(true)
  }

  private func fade(_ player: AVQueuePlayer, to target: Float, over duration: TimeInterval) {
    fadeTask?.cancel()
    fadeTask = Task {
      let steps = 12
      for step in 1...steps {
        guard !Task.isCancelled else { return }
        player.volume = target * Float(Double(step) / Double(steps))
        try? await Task.sleep(for: .seconds(duration / Double(steps)))
      }
    }
  }
}
