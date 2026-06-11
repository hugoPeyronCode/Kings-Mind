//
//  JourneyAtlas.swift
//  Kings Mind
//
//  Created by Hugo Peyron on 10/06/2026.
//

import Foundation

/// One stop on the Journey: a real place the player travels through.
struct JourneyWorld: Identifiable, Equatable {
  let id: String
  /// Short display name shown on banners and the Journey button.
  let name: String
  /// The real-world location, for flavor copy.
  let place: String
  let themeID: String

  static func == (lhs: JourneyWorld, rhs: JourneyWorld) -> Bool { lhs.id == rhs.id }
}

/// The Journey's route across the world: ten levels per stop, then onward.
/// Crossing a boundary (right after each milestone boss) retunes the whole
/// environment to the next place. The route loops past the last stop.
/// Drop photos in as `journey_<themeID>` assets — see ThemeCatalog.
enum JourneyAtlas {
  static let levelsPerWorld = 10

  static let worlds: [JourneyWorld] = [
    JourneyWorld(id: "dolomites", name: "The Dolomites", place: "Italian Alps", themeID: "mountain"),
    JourneyWorld(id: "ergChebbi", name: "Erg Chebbi", place: "Sahara, Morocco", themeID: "desertDunes"),
    JourneyWorld(id: "liRiver", name: "Li River", place: "Guilin, China", themeID: "liRiver"),
    JourneyWorld(id: "valdOrcia", name: "Val d'Orcia", place: "Tuscany, Italy", themeID: "tuscany"),
    JourneyWorld(id: "boraBora", name: "Bora Bora", place: "French Polynesia", themeID: "boraBora"),
    JourneyWorld(id: "highlands", name: "The Highlands", place: "Iceland", themeID: "iceland"),
    JourneyWorld(id: "arashiyama", name: "Arashiyama", place: "Kyoto, Japan", themeID: "bamboo"),
    JourneyWorld(id: "uyuni", name: "Salar de Uyuni", place: "Bolivia", themeID: "uyuni"),
    JourneyWorld(id: "tromso", name: "Tromsø Lights", place: "Norway", themeID: "aurora"),
    JourneyWorld(id: "antelope", name: "Antelope Canyon", place: "Arizona, USA", themeID: "antelope"),
  ]

  static func world(forLevel number: Int) -> JourneyWorld {
    let index = (max(number, 1) - 1) / levelsPerWorld
    return worlds[index % worlds.count]
  }

  /// True when `number` is the first level of a new world (level 1 excluded).
  static func entersNewWorld(atLevel number: Int) -> Bool {
    number > 1 && (number - 1).isMultiple(of: levelsPerWorld)
  }
}
