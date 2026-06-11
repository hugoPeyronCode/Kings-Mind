//
//  AudioCatalog.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//
//  ── HOW TO ADD AUDIO ───────────────────────────────────────────────────────
//  Drop files anywhere inside the "Kings Mind" folder (suggested:
//  Audio/Resources/). The Xcode project uses synced folders, so files are
//  bundled automatically — no target wiring needed.
//
//  Music: one playlist per theme, numbered tracks, m4a or mp3:
//      music_<playlistID>_01.m4a, music_<playlistID>_02.m4a, ...
//      e.g.  music_aurora_01.m4a, music_mountain_01.mp3
//      playlistIDs in use: mountain, aurora, breathe, night, rain, ocean, minimal
//
//  Sound effects, one file per event:
//      sfx_path_tick.m4a   — finger draws onto a tile
//      sfx_win.m4a         — level complete burst
//      sfx_hint.m4a        — a hint activates
//      sfx_banner.m4a      — level/victory banner slides in
//      sfx_goal_reached.m4a— daily goal reached
//      sfx_ui_tap.m4a      — generic button tap
//
//  Everything is optional: missing files simply play nothing.
//  ───────────────────────────────────────────────────────────────────────────

import Foundation

enum AudioCatalog {
  struct Playlist: Identifiable {
    let id: String
    let name: String
  }

  static let playlists: [Playlist] = [
    Playlist(id: "mountain", name: "Mountain Air"),
    Playlist(id: "aurora", name: "Polar Night"),
    Playlist(id: "breathe", name: "Slow Breath"),
    Playlist(id: "night", name: "Starlight"),
    Playlist(id: "rain", name: "Rainfall"),
    Playlist(id: "ocean", name: "Open Sea"),
    Playlist(id: "minimal", name: "Stillness"),
  ]

  private static let musicExtensions = ["m4a", "mp3"]
  private static let maxTracksPerPlaylist = 20

  /// All bundled tracks for a playlist, in numbered order. Empty when none shipped.
  static func musicURLs(forPlaylist id: String) -> [URL] {
    var urls: [URL] = []
    for index in 1...maxTracksPerPlaylist {
      let name = String(format: "music_%@_%02d", id, index)
      guard let url = musicExtensions.lazy
        .compactMap({ Bundle.main.url(forResource: name, withExtension: $0) })
        .first
      else { continue }
      urls.append(url)
    }
    return urls
  }

  static func sfxURL(named name: String) -> URL? {
    musicExtensions.lazy
      .compactMap { Bundle.main.url(forResource: name, withExtension: $0) }
      .first
  }
}
