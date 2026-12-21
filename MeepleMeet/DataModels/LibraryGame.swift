//
//  LibraryGame.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 20/12/2026.
//

import Foundation
import SwiftData

@Model
final class LibraryGame {
    #Unique<LibraryGame>([\.userID, \.id])

    var userID: UUID
    var id: UUID
    var title: String
    var gameDescription: String?
    var rulesURL: URL?
    var category: String?
    var minPlayers: Int?
    var maxPlayers: Int?
    var durationMinutes: Int?
    var minDurationMinutes: Int?
    var maxDurationMinutes: Int?
    var imageURL: URL?
    var ownerCount: Int?
    var placeholderEmoji: String?

    init(from game: GameCatalogItem, userID: UUID) {
        self.userID = userID
        self.id = game.id
        self.title = game.title
        self.gameDescription = game.description
        self.rulesURL = game.rulesURL
        self.category = game.category
        self.minPlayers = game.minPlayers
        self.maxPlayers = game.maxPlayers
        self.durationMinutes = game.durationMinutes
        self.minDurationMinutes = game.minDurationMinutes
        self.maxDurationMinutes = game.maxDurationMinutes
        self.imageURL = game.imageURL
        self.ownerCount = game.ownerCount
        self.placeholderEmoji = game.placeholderEmoji
    }

    func toCatalogItem() -> GameCatalogItem {
        GameCatalogItem(
            id: id,
            title: title,
            description: gameDescription,
            rulesURL: rulesURL,
            category: category,
            minPlayers: minPlayers,
            maxPlayers: maxPlayers,
            durationMinutes: durationMinutes,
            minDurationMinutes: minDurationMinutes,
            maxDurationMinutes: maxDurationMinutes,
            imageURL: imageURL,
            ownerCount: ownerCount,
            placeholderEmoji: placeholderEmoji
        )
    }
}
