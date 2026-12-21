//
//  LibraryActor.swift
//  MeepleMeet
//
//  Created by Joaquín Corugedo Rodríguez on 20/12/2026.
//

import Foundation
import Mastery26
import SwiftData

@ModelActor
actor LibraryActor {
    private var repository: any LibraryRepository = Repository()
    private var sessionUserID: UUID?

    func useRepository(_ repository: any LibraryRepository) {
        self.repository = repository
    }

    func getLatestGame() async throws -> GameCatalogItem {
        try await repository.getLatestCollectionGame()
    }

    func setSession(userID: UUID?) throws {
        guard sessionUserID != userID else { return }
        sessionUserID = nil
        var fetch = try LibraryGame.fetch(#Predicate { _ in true })
        fetch.fetchLimit = nil
        for game in try modelContext.fetch(fetch) {
            modelContext.delete(game)
        }
        try saveChanges()
        sessionUserID = userID
    }

    func loadLibraryGames(for userID: UUID) async throws {
        guard sessionUserID == userID else { throw CancellationError() }
        let games = try await repository.getCollection()
        try Task.checkCancellation()
        guard sessionUserID == userID else { throw CancellationError() }

        var fetch = try LibraryGame.fetch(#Predicate { $0.userID == userID })
        fetch.fetchLimit = nil
        let cached = try modelContext.fetch(fetch)
        let remoteIDs = Set(games.map(\.id))
        var cachedIDs = Set(cached.map(\.id))

        for game in cached where !remoteIDs.contains(game.id) {
            modelContext.delete(game)
        }
        for game in games where cachedIDs.insert(game.id).inserted {
            modelContext.insert(LibraryGame(from: game, userID: userID))
        }
        try saveChanges()
    }

    func addGame(_ game: GameCatalogItem, for userID: UUID) async throws -> Bool {
        guard sessionUserID == userID else { throw CancellationError() }
        let newlyAdded: Bool
        do {
            try await repository.addToCollection(gameID: game.id)
            newlyAdded = true
        } catch NetworkError.status(409) {
            // El juego ya pertenece a la ludoteca del servidor.
            newlyAdded = false
        }
        guard sessionUserID == userID else { throw CancellationError() }

        let gameID = game.id
        let existing = try modelContext.fetch(
            LibraryGame.fetch(#Predicate { $0.userID == userID && $0.id == gameID })
        ).first
        if existing == nil {
            modelContext.insert(LibraryGame(from: game, userID: userID))
            try saveChanges()
        }
        return newlyAdded
    }

    func removeGame(id gameID: UUID, for userID: UUID) async throws {
        guard sessionUserID == userID else { throw CancellationError() }
        try await repository.removeFromCollection(gameID: gameID)
        guard sessionUserID == userID else { throw CancellationError() }

        let game = try modelContext.fetch(
            LibraryGame.fetch(#Predicate { $0.userID == userID && $0.id == gameID })
        ).first
        if let game {
            modelContext.delete(game)
        }
        try saveChanges()
    }

    private func saveChanges() throws {
        guard modelContext.hasChanges else { return }
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
}
